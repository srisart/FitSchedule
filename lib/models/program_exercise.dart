class ProgramExercise {
  final String id;
  final String programId;
  final String exerciseId;
  final int? sets;
  final int? reps;
  final int? durationSec;
  final double? weightKg;
  final int orderIndex;
  final String? exerciseName;
  final String? muscleGroup;
  final String? type;

  ProgramExercise({
    required this.id,
    required this.programId,
    required this.exerciseId,
    this.sets,
    this.reps,
    this.durationSec,
    this.weightKg,
    required this.orderIndex,
    this.exerciseName,
    this.muscleGroup,
    this.type,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'program_id': programId,
        'exercise_id': exerciseId,
        'sets': sets,
        'reps': reps,
        'duration_sec': durationSec,
        'weight_kg': weightKg,
        'order_index': orderIndex,
      };

  factory ProgramExercise.fromMap(Map<String, dynamic> map) => ProgramExercise(
        id: map['id'] as String,
        programId: map['program_id'] as String,
        exerciseId: map['exercise_id'] as String,
        sets: map['sets'] as int?,
        reps: map['reps'] as int?,
        durationSec: map['duration_sec'] as int?,
        weightKg: (map['weight_kg'] as num?)?.toDouble(),
        orderIndex: map['order_index'] as int,
        exerciseName: map['exercise_name'] as String?,
        muscleGroup: map['muscle_group'] as String?,
        type: map['type'] as String?,
      );

  String get displayDetail {
    if (type == 'cardio' && durationSec != null) {
      final min = (durationSec! / 60).ceil();
      return '$min mnt';
    }
    if (sets != null && reps != null) return '$sets×$reps';
    if (sets != null) return '$sets set';
    return '';
  }
}
