part of 'workout_log_cubit.dart';

abstract class WorkoutLogState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WorkoutLogInitial extends WorkoutLogState {}

class WorkoutLogLoading extends WorkoutLogState {}

class WorkoutLogLoaded extends WorkoutLogState {
  final List<WorkoutLog> logs;
  final DateTime? selectedDate;

  WorkoutLogLoaded(this.logs, {this.selectedDate});

  @override
  List<Object?> get props => [logs, selectedDate];
}

class WorkoutLogError extends WorkoutLogState {
  final String message;

  WorkoutLogError(this.message);

  @override
  List<Object?> get props => [message];
}
