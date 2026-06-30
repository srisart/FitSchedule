part of 'exercise_cubit.dart';

abstract class ExerciseState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ExerciseInitial extends ExerciseState {}

class ExerciseLoading extends ExerciseState {}

class ExerciseLoaded extends ExerciseState {
  final List<Exercise> exercises;

  ExerciseLoaded(this.exercises);

  @override
  List<Object?> get props => [exercises];
}

class ProgramExerciseLoaded extends ExerciseState {
  final List<ProgramExercise> items;

  ProgramExerciseLoaded(this.items);

  @override
  List<Object?> get props => [items];
}

class ExerciseError extends ExerciseState {
  final String message;

  ExerciseError(this.message);

  @override
  List<Object?> get props => [message];
}
