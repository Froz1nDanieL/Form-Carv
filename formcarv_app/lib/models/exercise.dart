class Exercise {
  const Exercise({
    required this.id,
    required this.nameZh,
    required this.nameEn,
    required this.category,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.difficulty,
    required this.instructions,
    required this.commonMistakes,
  });

  final int id;
  final String nameZh;
  final String nameEn;
  final String category;
  final String primaryMuscle;
  final String secondaryMuscles;
  final String equipment;
  final String difficulty;
  final String instructions;
  final String commonMistakes;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: (json['id'] as num).toInt(),
      nameZh: json['nameZh'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      category: json['category'] as String? ?? '',
      primaryMuscle: json['primaryMuscle'] as String? ?? '',
      secondaryMuscles: json['secondaryMuscles'] as String? ?? '',
      equipment: json['equipment'] as String? ?? '',
      difficulty: json['difficulty'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
      commonMistakes: json['commonMistakes'] as String? ?? '',
    );
  }
}
