import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/exercise.dart';
import '../../models/program_exercise.dart';
import '../../services/database_service.dart';

part 'exercise_state.dart';

class ExerciseCubit extends Cubit<ExerciseState> {
  final DatabaseService _db;

  ExerciseCubit(this._db) : super(ExerciseInitial());

  Future<void> loadExercises() async {
    emit(ExerciseLoading());
    try {
      final rows = await _db.getExercises();
      final exercises = rows.map(Exercise.fromMap).toList();
      emit(ExerciseLoaded(exercises));
    } catch (e) {
      emit(ExerciseError(e.toString()));
    }
  }

  Future<void> addExercise(Exercise exercise) async {
    await _db.insertExercise(exercise.toMap());
    await loadExercises();
  }

  Future<void> deleteExercise(String id) async {
    await _db.deleteExercise(id);
    await loadExercises();
  }

  Future<void> loadProgramExercises(String programId) async {
    emit(ExerciseLoading());
    try {
      final rows = await _db.getProgramExercises(programId);
      final items = rows.map(ProgramExercise.fromMap).toList();
      emit(ProgramExerciseLoaded(items));
    } catch (e) {
      emit(ExerciseError(e.toString()));
    }
  }

  Future<void> addProgramExercise(ProgramExercise item) async {
    await _db.insertProgramExercise(item.toMap());
  }

  Future<void> deleteProgramExercise(String id, String programId) async {
    await _db.deleteProgramExercise(id);
    await loadProgramExercises(programId);
  }
}
