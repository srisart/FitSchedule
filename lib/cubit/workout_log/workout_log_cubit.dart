import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/workout_log.dart';
import '../../services/database_service.dart';

part 'workout_log_state.dart';

class WorkoutLogCubit extends Cubit<WorkoutLogState> {
  final DatabaseService _db;

  WorkoutLogCubit(this._db) : super(WorkoutLogInitial());

  Future<void> loadTodayLogs() async {
    emit(WorkoutLogLoading());
    try {
      final today = DateTime.now().toIso8601String().split('T').first;
      final rows = await _db.getLogs(date: today);
      final logs = rows.map(WorkoutLog.fromMap).toList();
      emit(WorkoutLogLoaded(logs, selectedDate: DateTime.now()));
    } catch (e) {
      emit(WorkoutLogError(e.toString()));
    }
  }

  Future<void> loadLogsForDate(DateTime date) async {
    emit(WorkoutLogLoading());
    try {
      final dateStr = date.toIso8601String().split('T').first;
      final rows = await _db.getLogs(date: dateStr);
      final logs = rows.map(WorkoutLog.fromMap).toList();
      emit(WorkoutLogLoaded(logs, selectedDate: date));
    } catch (e) {
      emit(WorkoutLogError(e.toString()));
    }
  }

  Future<void> loadAllLogs() async {
    emit(WorkoutLogLoading());
    try {
      final rows = await _db.getLogs();
      final logs = rows.map(WorkoutLog.fromMap).toList();
      emit(WorkoutLogLoaded(logs, selectedDate: null));
    } catch (e) {
      emit(WorkoutLogError(e.toString()));
    }
  }

  Future<void> addLog(WorkoutLog log) async {
    await _db.insertLog(log.toMap());
    await loadTodayLogs();
  }

  Future<void> completeLog(WorkoutLog log) async {
    final updated = log.copyWith(completed: true);
    await _db.updateLog(updated.toMap());
    await loadTodayLogs();
  }

  Future<void> updateLog(WorkoutLog log) async {
    await _db.updateLog(log.toMap());
    if (state is WorkoutLogLoaded) {
      final current = state as WorkoutLogLoaded;
      if (current.selectedDate != null) {
        await loadLogsForDate(current.selectedDate!);
      } else {
        await loadAllLogs();
      }
    } else {
      await loadTodayLogs();
    }
  }

  Future<WorkoutLog?> getLogForProgramToday(String programId) async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final row = await _db.getLogForProgramToday(programId, today);
    return row != null ? WorkoutLog.fromMap(row) : null;
  }

  int get completedToday {
    if (state is! WorkoutLogLoaded) return 0;
    return (state as WorkoutLogLoaded).logs.where((l) => l.completed).length;
  }

  int calculateStreak() {
    if (state is! WorkoutLogLoaded) return 0;
    return _streakFromDates(
      (state as WorkoutLogLoaded).logs.where((l) => l.completed).map((l) => l.date).toSet(),
    );
  }

  Future<int> fetchStreak() async {
    final rows = await _db.getCompletedLogs();
    final dates = rows
        .map((r) => DateTime.parse(r['date'] as String))
        .toSet();
    return _streakFromDates(dates);
  }

  int _streakFromDates(Set<DateTime> dates) {
    if (dates.isEmpty) return 0;

    final normalized = dates
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    var streak = 0;
    var check = DateTime.now();
    check = DateTime(check.year, check.month, check.day);

    if (!normalized.contains(check)) {
      check = check.subtract(const Duration(days: 1));
    }

    while (normalized.contains(check)) {
      streak++;
      check = check.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
