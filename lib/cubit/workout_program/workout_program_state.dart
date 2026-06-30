part of 'workout_program_cubit.dart';

abstract class WorkoutProgramState extends Equatable {
  @override
  List<Object?> get props => [];
}

class WorkoutProgramInitial extends WorkoutProgramState {}

class WorkoutProgramLoading extends WorkoutProgramState {}

class WorkoutProgramLoaded extends WorkoutProgramState {
  final List<WorkoutProgram> programs;

  WorkoutProgramLoaded(this.programs);

  @override
  List<Object?> get props => [programs];
}

class WorkoutProgramError extends WorkoutProgramState {
  final String message;

  WorkoutProgramError(this.message);

  @override
  List<Object?> get props => [message];
}
