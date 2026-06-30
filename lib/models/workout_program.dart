class WorkoutProgram {
  final String id;
  final String name;
  final String? description;
  final List<int> activeDays;
  final DateTime createdAt;

  WorkoutProgram({
    required this.id,
    required this.name,
    this.description,
    required this.activeDays,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'active_days': activeDays.join(','),
        'created_at': createdAt.toIso8601String(),
      };

  factory WorkoutProgram.fromMap(Map<String, dynamic> map) => WorkoutProgram(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String?,
        activeDays: (map['active_days'] as String)
            .split(',')
            .where((s) => s.isNotEmpty)
            .map(int.parse)
            .toList(),
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  WorkoutProgram copyWith({
    String? id,
    String? name,
    String? description,
    List<int>? activeDays,
    DateTime? createdAt,
  }) =>
      WorkoutProgram(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        activeDays: activeDays ?? this.activeDays,
        createdAt: createdAt ?? this.createdAt,
      );
}
