part of 'stats_cubit.dart';

abstract class StatsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class StatsInitial extends StatsState {}

class StatsLoading extends StatsState {}

class StatsLoaded extends StatsState {
  final StatsPeriod period;
  final int totalSessions;
  final int totalMinutes;
  final int totalCalories;
  final int streak;
  final List<int> weeklyFrequency;
  final List<Map<String, dynamic>> muscleGroupStats;

  StatsLoaded({
    required this.period,
    required this.totalSessions,
    required this.totalMinutes,
    required this.totalCalories,
    required this.streak,
    required this.weeklyFrequency,
    required this.muscleGroupStats,
  });

  @override
  List<Object?> get props => [
        period,
        totalSessions,
        totalMinutes,
        totalCalories,
        streak,
        weeklyFrequency,
        muscleGroupStats,
      ];
}

class StatsError extends StatsState {
  final String message;

  StatsError(this.message);

  @override
  List<Object?> get props => [message];
}
