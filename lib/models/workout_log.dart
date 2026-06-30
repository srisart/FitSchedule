class WorkoutLog {
  final String id;
  final String programId;
  final DateTime date;
  final int? durationMin;
  final int? calories;
  final String? notes;
  final bool completed;
  final String? programName;

  WorkoutLog({
    required this.id,
    required this.programId,
    required this.date,
    this.durationMin,
    this.calories,
    this.notes,
    this.completed = false,
    this.programName,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'program_id': programId,
        'date': date.toIso8601String().split('T').first,
        'duration_min': durationMin,
        'calories': calories,
        'notes': notes,
        'completed': completed ? 1 : 0,
      };

  factory WorkoutLog.fromMap(Map<String, dynamic> map) => WorkoutLog(
        id: map['id'] as String,
        programId: map['program_id'] as String,
        date: DateTime.parse(map['date'] as String),
        durationMin: map['duration_min'] as int?,
        calories: map['calories'] as int?,
        notes: map['notes'] as String?,
        completed: map['completed'] == 1,
        programName: map['program_name'] as String?,
      );

  WorkoutLog copyWith({
    String? id,
    String? programId,
    DateTime? date,
    int? durationMin,
    int? calories,
    String? notes,
    bool? completed,
    String? programName,
  }) =>
      WorkoutLog(
        id: id ?? this.id,
        programId: programId ?? this.programId,
        date: date ?? this.date,
        durationMin: durationMin ?? this.durationMin,
        calories: calories ?? this.calories,
        notes: notes ?? this.notes,
        completed: completed ?? this.completed,
        programName: programName ?? this.programName,
      );
}
