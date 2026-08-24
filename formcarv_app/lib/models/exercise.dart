class Exercise {
  const Exercise({
    required this.id,
    this.sourceId = '',
    required this.nameZh,
    required this.nameEn,
    required this.bodyPart,
    required this.primaryMuscle,
    required this.secondaryMuscles,
    required this.equipment,
    required this.instructions,
  });

  final int id;
  final String sourceId;
  final String nameZh;
  final String nameEn;
  final String bodyPart;
  final String primaryMuscle;
  final List<String> secondaryMuscles;
  final String equipment;
  final String instructions;

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: (json['id'] as num).toInt(),
      sourceId: json['sourceId'] as String? ?? '',
      nameZh: json['nameZh'] as String? ?? '',
      nameEn: json['nameEn'] as String? ?? '',
      bodyPart: json['bodyPart'] as String? ?? '',
      primaryMuscle: json['primaryMuscle'] as String? ?? '',
      secondaryMuscles: (json['secondaryMuscles'] as List<dynamic>? ?? [])
          .map((item) => item as String)
          .toList(),
      equipment: json['equipment'] as String? ?? '',
      instructions: json['instructions'] as String? ?? '',
    );
  }
}

class ExerciseTaxonomyItem {
  const ExerciseTaxonomyItem({required this.code, required this.nameZh});

  final String code;
  final String nameZh;

  factory ExerciseTaxonomyItem.fromJson(Map<String, dynamic> json) {
    return ExerciseTaxonomyItem(
      code: json['code'] as String,
      nameZh: json['nameZh'] as String,
    );
  }
}

class ExerciseTaxonomy {
  ExerciseTaxonomy({
    required this.bodyParts,
    required this.equipment,
    required this.muscles,
  }) : _bodyPartNames = {for (final item in bodyParts) item.code: item.nameZh},
       _equipmentNames = {for (final item in equipment) item.code: item.nameZh},
       _muscleNames = {for (final item in muscles) item.code: item.nameZh};

  final List<ExerciseTaxonomyItem> bodyParts;
  final List<ExerciseTaxonomyItem> equipment;
  final List<ExerciseTaxonomyItem> muscles;
  final Map<String, String> _bodyPartNames;
  final Map<String, String> _equipmentNames;
  final Map<String, String> _muscleNames;

  factory ExerciseTaxonomy.fromJson(Map<String, dynamic> json) {
    List<ExerciseTaxonomyItem> items(String key) =>
        (json[key] as List<dynamic>? ?? [])
            .map(
              (item) =>
                  ExerciseTaxonomyItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();

    return ExerciseTaxonomy(
      bodyParts: items('bodyParts'),
      equipment: items('equipment'),
      muscles: items('muscles'),
    );
  }

  String bodyPartNameZh(String code) => _required(_bodyPartNames, code);
  String equipmentNameZh(String code) => _required(_equipmentNames, code);
  String muscleNameZh(String code) => _required(_muscleNames, code);

  List<String> muscleNamesZh(Iterable<String> codes) {
    return codes.map(muscleNameZh).toList();
  }

  String _required(Map<String, String> names, String code) {
    final name = names[code];
    if (name == null) throw StateError('未知动作 taxonomy code: $code');
    return name;
  }
}
