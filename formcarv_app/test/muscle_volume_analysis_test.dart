import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/models/exercise.dart';
import 'package:formcarv_app/models/workout.dart';
import 'package:formcarv_app/services/muscle_volume_analysis.dart';

void main() {
  const bench = Exercise(
    id: 1,
    nameZh: '杠铃卧推',
    nameEn: 'Barbell Bench Press',
    category: '胸部',
    primaryMuscle: '胸大肌',
    secondaryMuscles: '肱三头肌,三角肌前束',
    equipment: '杠铃',
    difficulty: '中级',
    instructions: '',
    commonMistakes: '',
  );

  const pulldown = Exercise(
    id: 2,
    nameZh: '高位下拉',
    nameEn: 'Lat Pulldown',
    category: '背部',
    primaryMuscle: '背阔肌',
    secondaryMuscles: '肱二头肌',
    equipment: '器械',
    difficulty: '初级',
    instructions: '',
    commonMistakes: '',
  );

  const pushup = Exercise(
    id: 3,
    nameZh: '俯卧撑',
    nameEn: 'Push-up',
    category: '胸部',
    primaryMuscle: '胸大肌',
    secondaryMuscles: '肱三头肌,核心',
    equipment: '自重',
    difficulty: '初级',
    instructions: '',
    commonMistakes: '',
  );

  final range = MuscleAnalysisRange(
    start: DateTime(2026, 6, 1),
    end: DateTime(2026, 6, 7),
  );

  test('counts primary muscle hard sets with weight 1', () {
    final analysis = analyzeMuscleVolume(
      exercises: const [bench],
      workouts: [
        _workout(
          exerciseId: 1,
          exerciseName: '杠铃卧推',
          sets: [_set(weight: 80, reps: 8), _set(weight: 80, reps: 8)],
        ),
      ],
      range: range,
    );

    final chest = analysis.results.firstWhere((item) => item.muscle == '胸');
    expect(chest.weightedHardSets, 2);
    expect(chest.tonnage, 1280);
    expect(chest.trainingSessions, 1);
  });

  test('counts secondary muscle hard sets with weight 0.5', () {
    final analysis = analyzeMuscleVolume(
      exercises: const [bench],
      workouts: [
        _workout(
          exerciseId: 1,
          exerciseName: '杠铃卧推',
          sets: [_set(weight: 80, reps: 8), _set(weight: 80, reps: 8)],
        ),
      ],
      range: range,
    );

    final triceps = analysis.results.firstWhere((item) => item.muscle == '肱三头');
    expect(triceps.weightedHardSets, 1);
    expect(triceps.tonnage, 640);
  });

  test('aggregates multiple exercises and contribution share', () {
    final analysis = analyzeMuscleVolume(
      exercises: const [bench, pulldown],
      workouts: [
        _workout(
          exerciseId: 1,
          exerciseName: '杠铃卧推',
          sets: [_set(weight: 80, reps: 8), _set(weight: 82.5, reps: 6)],
        ),
        _workout(
          id: 2,
          exerciseId: 2,
          exerciseName: '高位下拉',
          sets: [_set(weight: 60, reps: 10), _set(weight: 60, reps: 10)],
        ),
      ],
      range: range,
    );

    final back = analysis.results.firstWhere((item) => item.muscle == '背');
    final biceps = analysis.results.firstWhere((item) => item.muscle == '肱二头');
    expect(back.weightedHardSets, 2);
    expect(biceps.weightedHardSets, 1);
    expect(back.contributions.single.exerciseName, '高位下拉');
    expect(back.contributions.single.share, 1);
  });

  test('returns zero volume for empty workouts', () {
    final analysis = analyzeMuscleVolume(
      exercises: const [bench],
      workouts: const [],
      range: range,
    );

    expect(analysis.isEmpty, isTrue);
    expect(analysis.totalWeightedSets, 0);
  });

  test('handles bodyweight or missing weight without calculation errors', () {
    final analysis = analyzeMuscleVolume(
      exercises: const [pushup],
      workouts: [
        _workout(
          exerciseId: 3,
          exerciseName: '俯卧撑',
          sets: [_set(weight: null, reps: 12), _set(weight: null, reps: 10)],
        ),
      ],
      range: range,
    );

    final chest = analysis.results.firstWhere((item) => item.muscle == '胸');
    final core = analysis.results.firstWhere((item) => item.muscle == '核心');
    expect(chest.weightedHardSets, 2);
    expect(chest.tonnage, 0);
    expect(core.weightedHardSets, 1);
  });
}

WorkoutResponse _workout({
  int id = 1,
  required int exerciseId,
  required String exerciseName,
  required List<WorkoutSetResponse> sets,
}) {
  return WorkoutResponse(
    id: id,
    title: '测试训练',
    workoutDate: '2026-06-03',
    durationMinutes: 60,
    notes: '',
    createdAt: '2026-06-03T12:00:00',
    exercises: [
      WorkoutExerciseResponse(
        id: id,
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        orderIndex: 1,
        sets: sets,
      ),
    ],
  );
}

WorkoutSetResponse _set({required double? weight, required int reps}) {
  return WorkoutSetResponse(
    id: reps,
    setIndex: reps,
    weight: weight,
    reps: reps,
    rpe: 8,
    isWarmup: false,
  );
}
