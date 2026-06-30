class Exercise {
  final String id;
  final String name;
  final String muscleGroup;
  final String type;
  final bool isCustom;

  Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.type,
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'muscle_group': muscleGroup,
        'type': type,
        'is_custom': isCustom ? 1 : 0,
      };

  factory Exercise.fromMap(Map<String, dynamic> map) => Exercise(
        id: map['id'] as String,
        name: map['name'] as String,
        muscleGroup: map['muscle_group'] as String,
        type: map['type'] as String,
        isCustom: map['is_custom'] == 1,
      );
}
