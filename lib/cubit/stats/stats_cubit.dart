import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../services/database_service.dart';

part 'stats_state.dart';

enum StatsPeriod { week, month, allTime }

class StatsCubit extends Cubit<StatsState> {
  final DatabaseService _db;

  StatsCubit(this._db) : super(StatsInitial());

  Future<void> loadStats({StatsPeriod period = StatsPeriod.week}) async {
    emit(StatsLoading());
    try {
      final now = DateTime.now();
      final DateTime start;
      switch (period) {
        case StatsPeriod.week:
          start = now.subtract(Duration(days: now.weekday - 1));
        case StatsPeriod.month:
          start = DateTime(now.year, now.month, 1);
        case StatsPeriod.allTime:
          start = DateTime(2000);
      }

      final logs = await _db.getLogsInRange(
        DateTime(start.year, start.month, start.day),
        DateTime(now.year, now.month, now.day),
      );

      final totalSessions = logs.length;
      var totalMinutes = 0;
      var totalCalories = 0;
      for (final log in logs) {
        totalMinutes += (log['duration_min'] as int?) ?? 0;
        totalCalories += (log['calories'] as int?) ?? 0;
      }

      final streak = await _calculateStreak();
      final weeklyFreq = await _weeklyFrequency();
      final muscleStats = await _db.getMuscleGroupStats();

      emit(StatsLoaded(
        period: period,
        totalSessions: totalSessions,
        totalMinutes: totalMinutes,
        totalCalories: totalCalories,
        streak: streak,
        weeklyFrequency: weeklyFreq,
        muscleGroupStats: muscleStats,
      ));
    } catch (e) {
      emit(StatsError(e.toString()));
    }
  }

  Future<int> _calculateStreak() async {
    final rows = await _db.getCompletedLogs();
    if (rows.isEmpty) return 0;

    final dates = rows
        .map((r) {
          final d = DateTime.parse(r['date'] as String);
          return DateTime(d.year, d.month, d.day);
        })
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    var streak = 0;
    var check = DateTime.now();
    check = DateTime(check.year, check.month, check.day);

    if (!dates.contains(check)) {
      check = check.subtract(const Duration(days: 1));
    }

    while (dates.contains(check)) {
      streak++;
      check = check.subtract(const Duration(days: 1));
    }
    return streak;
  }

  Future<List<int>> _weeklyFrequency() async {
    final now = DateTime.now();
    final start = now.subtract(Duration(days: now.weekday - 1));
    final logs = await _db.getLogsInRange(
      DateTime(start.year, start.month, start.day),
      DateTime(now.year, now.month, now.day),
    );

    final freq = List.filled(7, 0);
    for (final log in logs) {
      final date = DateTime.parse(log['date'] as String);
      final idx = date.weekday - 1;
      freq[idx]++;
    }
    return freq;
  }
}
