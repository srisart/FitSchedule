import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../models/workout_program.dart';
import '../../services/database_service.dart';

part 'workout_program_state.dart';

class WorkoutProgramCubit extends Cubit<WorkoutProgramState> {
  final DatabaseService _db;

  WorkoutProgramCubit(this._db) : super(WorkoutProgramInitial());

  Future<void> loadPrograms() async {
    emit(WorkoutProgramLoading());
    try {
      final rows = await _db.getPrograms();
      final programs = rows.map(WorkoutProgram.fromMap).toList();
      emit(WorkoutProgramLoaded(programs));
    } catch (e) {
      emit(WorkoutProgramError(e.toString()));
    }
  }

  Future<void> addProgram(WorkoutProgram program) async {
    await _db.insertProgram(program.toMap());
    await loadPrograms();
  }

  Future<void> deleteProgram(String id) async {
    await _db.deleteProgram(id);
    await loadPrograms();
  }

  List<WorkoutProgram> getTodayPrograms() {
    if (state is! WorkoutProgramLoaded) return [];
    final today = DateTime.now().weekday;
    return (state as WorkoutProgramLoaded)
        .programs
        .where((p) => p.activeDays.contains(today))
        .toList();
  }
}
