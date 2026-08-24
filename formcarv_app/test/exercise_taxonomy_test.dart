import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/models/exercise.dart';

void main() {
  test('parses canonical exercise codes and secondary muscle array', () {
    final exercise = Exercise.fromJson({
      'id': 7,
      'sourceId': '0047',
      'nameZh': '杠铃卧推',
      'nameEn': 'barbell bench press',
      'bodyPart': 'chest',
      'primaryMuscle': 'pectorals',
      'secondaryMuscles': ['triceps', 'deltoids'],
      'equipment': 'barbell',
      'instructions': '控制下放。',
    });

    expect(exercise.bodyPart, 'chest');
    expect(exercise.secondaryMuscles, ['triceps', 'deltoids']);
  });

  test('maps taxonomy codes to Chinese labels', () {
    final taxonomy = ExerciseTaxonomy.fromJson({
      'bodyParts': [
        {'code': 'chest', 'nameZh': '胸部'},
      ],
      'equipment': [
        {'code': 'barbell', 'nameZh': '杠铃'},
      ],
      'muscles': [
        {'code': 'pectorals', 'nameZh': '胸肌'},
        {'code': 'triceps', 'nameZh': '肱三头肌'},
      ],
    });

    expect(taxonomy.bodyPartNameZh('chest'), '胸部');
    expect(taxonomy.equipmentNameZh('barbell'), '杠铃');
    expect(taxonomy.muscleNameZh('pectorals'), '胸肌');
    expect(taxonomy.muscleNamesZh(['triceps']), ['肱三头肌']);
  });
}
