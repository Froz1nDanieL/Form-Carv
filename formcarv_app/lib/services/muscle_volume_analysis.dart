import '../models/exercise.dart';
import '../models/workout.dart';

const muscleGroupOrder = [
  '胸',
  '背',
  '肩',
  '肱二头',
  '肱三头',
  '股四头',
  '腘绳肌',
  '臀',
  '核心',
  '小腿',
];

class MuscleRecommendation {
  const MuscleRecommendation({
    this.minWeeklySets = 10,
    this.maxWeeklySets = 20,
  });

  final double minWeeklySets;
  final double maxWeeklySets;

  double minForDays(int days) => minWeeklySets * days / 7;
  double maxForDays(int days) => maxWeeklySets * days / 7;
}

class MuscleAnalysisRange {
  const MuscleAnalysisRange({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  int get dayCount => end.difference(start).inDays + 1;

  MuscleAnalysisRange previous() {
    final days = dayCount;
    final previousEnd = start.subtract(const Duration(days: 1));
    return MuscleAnalysisRange(
      start: previousEnd.subtract(Duration(days: days - 1)),
      end: previousEnd,
    );
  }

  bool contains(DateTime date) {
    final normalized = _dateOnly(date);
    return !normalized.isBefore(start) && !normalized.isAfter(end);
  }

  static MuscleAnalysisRange last7Days(DateTime now) {
    final today = _dateOnly(now);
    return MuscleAnalysisRange(
      start: today.subtract(const Duration(days: 6)),
      end: today,
    );
  }

  static MuscleAnalysisRange last30Days(DateTime now) {
    final today = _dateOnly(now);
    return MuscleAnalysisRange(
      start: today.subtract(const Duration(days: 29)),
      end: today,
    );
  }

  static MuscleAnalysisRange thisWeek(DateTime now) {
    final today = _dateOnly(now);
    return MuscleAnalysisRange(
      start: today.subtract(Duration(days: today.weekday - 1)),
      end: today,
    );
  }

  static MuscleAnalysisRange lastWeek(DateTime now) {
    final today = _dateOnly(now);
    final thisWeekStart = today.subtract(Duration(days: today.weekday - 1));
    return MuscleAnalysisRange(
      start: thisWeekStart.subtract(const Duration(days: 7)),
      end: thisWeekStart.subtract(const Duration(days: 1)),
    );
  }
}

enum MuscleVolumeStatus { low, balanced, high }

enum MuscleVolumeTrend { down, stable, up }

class ExerciseMuscleMapping {
  const ExerciseMuscleMapping({
    required this.exerciseId,
    required this.exerciseName,
    required this.primaryMuscles,
    required this.secondaryMuscles,
  });

  final int? exerciseId;
  final String exerciseName;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;

  factory ExerciseMuscleMapping.fromExercise(Exercise exercise) {
    return ExerciseMuscleMapping(
      exerciseId: exercise.id,
      exerciseName: exercise.nameZh,
      primaryMuscles: [normalizeMuscleName(exercise.primaryMuscle)],
      secondaryMuscles: exercise.secondaryMuscles
          .map(normalizeMuscleName)
          .where((muscle) => muscle.isNotEmpty)
          .toSet()
          .toList(),
    );
  }
}

class MuscleActionContribution {
  const MuscleActionContribution({
    required this.exerciseName,
    required this.weightedSets,
    required this.tonnage,
    required this.share,
  });

  final String exerciseName;
  final double weightedSets;
  final double tonnage;
  final double share;
}

class MuscleVolumeResult {
  const MuscleVolumeResult({
    required this.muscle,
    required this.weightedHardSets,
    required this.trainingSessions,
    required this.tonnage,
    required this.status,
    required this.trend,
    required this.trendDelta,
    required this.contributions,
  });

  final String muscle;
  final double weightedHardSets;
  final int trainingSessions;
  final double tonnage;
  final MuscleVolumeStatus status;
  final MuscleVolumeTrend trend;
  final double trendDelta;
  final List<MuscleActionContribution> contributions;
}

class MuscleVolumeAnalysis {
  const MuscleVolumeAnalysis({
    required this.range,
    required this.results,
    required this.totalWeightedSets,
    required this.totalTonnage,
  });

  final MuscleAnalysisRange range;
  final List<MuscleVolumeResult> results;
  final double totalWeightedSets;
  final double totalTonnage;

  bool get isEmpty => results.every((result) => result.weightedHardSets == 0);
}

MuscleVolumeAnalysis analyzeMuscleVolume({
  required List<WorkoutResponse> workouts,
  required List<Exercise> exercises,
  required MuscleAnalysisRange range,
  MuscleRecommendation recommendation = const MuscleRecommendation(),
}) {
  final mappings = {
    for (final exercise in exercises)
      if (exercise.id > 0)
        exercise.id: ExerciseMuscleMapping.fromExercise(exercise),
  };
  final mappingsByName = {
    for (final exercise in exercises)
      if (exercise.nameZh.isNotEmpty)
        exercise.nameZh: ExerciseMuscleMapping.fromExercise(exercise),
  };

  final current = _aggregate(workouts, mappings, mappingsByName, range);
  final previous = _aggregate(
    workouts,
    mappings,
    mappingsByName,
    range.previous(),
  );
  final minSets = recommendation.minForDays(range.dayCount);
  final maxSets = recommendation.maxForDays(range.dayCount);

  final muscles =
      {...muscleGroupOrder, ...current.keys, ...previous.keys}.toList()
        ..sort((a, b) {
          final ai = muscleGroupOrder.indexOf(a);
          final bi = muscleGroupOrder.indexOf(b);
          if (ai == -1 && bi == -1) return a.compareTo(b);
          if (ai == -1) return 1;
          if (bi == -1) return -1;
          return ai.compareTo(bi);
        });

  final results = <MuscleVolumeResult>[];
  for (final muscle in muscles) {
    final bucket = current[muscle] ?? _MuscleBucket(muscle);
    final previousSets = previous[muscle]?.weightedSets ?? 0;
    final delta = bucket.weightedSets - previousSets;
    final contributions = bucket.contributions.entries.map((entry) {
      final contribution = entry.value;
      final share = bucket.weightedSets <= 0
          ? 0.0
          : contribution.weightedSets / bucket.weightedSets;
      return MuscleActionContribution(
        exerciseName: entry.key,
        weightedSets: contribution.weightedSets,
        tonnage: contribution.tonnage,
        share: share,
      );
    }).toList()..sort((a, b) => b.weightedSets.compareTo(a.weightedSets));

    results.add(
      MuscleVolumeResult(
        muscle: muscle,
        weightedHardSets: bucket.weightedSets,
        trainingSessions: bucket.sessionKeys.length,
        tonnage: bucket.tonnage,
        status: _statusFor(bucket.weightedSets, minSets, maxSets),
        trend: _trendFor(delta),
        trendDelta: delta,
        contributions: contributions.take(5).toList(),
      ),
    );
  }

  return MuscleVolumeAnalysis(
    range: range,
    results: results,
    totalWeightedSets: results.fold(
      0,
      (sum, item) => sum + item.weightedHardSets,
    ),
    totalTonnage: results.fold(0, (sum, item) => sum + item.tonnage),
  );
}

Map<String, _MuscleBucket> _aggregate(
  List<WorkoutResponse> workouts,
  Map<int, ExerciseMuscleMapping> mappings,
  Map<String, ExerciseMuscleMapping> mappingsByName,
  MuscleAnalysisRange range,
) {
  final buckets = <String, _MuscleBucket>{};
  for (final workout in workouts) {
    final workoutDate = _tryParseDate(workout.workoutDate);
    if (workoutDate == null || !range.contains(workoutDate)) {
      continue;
    }
    final sessionKey = workout.id == 0
        ? workout.workoutDate
        : workout.id.toString();
    for (final exercise in workout.exercises) {
      final hardSets = exercise.sets.where((set) => !set.isWarmup).toList();
      if (hardSets.isEmpty) {
        continue;
      }
      final mapping = exercise.exerciseId == null
          ? mappingsByName[exercise.exerciseName]
          : mappings[exercise.exerciseId!] ??
                mappingsByName[exercise.exerciseName];
      if (mapping == null) {
        continue;
      }
      final setCount = hardSets.length.toDouble();
      final tonnage = hardSets.fold<double>(
        0,
        (sum, set) => sum + ((set.weight ?? 0) * (set.reps ?? 0)),
      );
      for (final muscle in mapping.primaryMuscles) {
        _addVolume(
          buckets,
          muscle,
          exercise.exerciseName,
          sessionKey,
          setCount,
          tonnage,
          1,
        );
      }
      for (final muscle in mapping.secondaryMuscles) {
        _addVolume(
          buckets,
          muscle,
          exercise.exerciseName,
          sessionKey,
          setCount,
          tonnage,
          .5,
        );
      }
    }
  }
  return buckets;
}

void _addVolume(
  Map<String, _MuscleBucket> buckets,
  String muscle,
  String exerciseName,
  String sessionKey,
  double setCount,
  double tonnage,
  double weight,
) {
  final bucket = buckets.putIfAbsent(muscle, () => _MuscleBucket(muscle));
  final weightedSets = setCount * weight;
  final weightedTonnage = tonnage * weight;
  bucket.weightedSets += weightedSets;
  bucket.tonnage += weightedTonnage;
  bucket.sessionKeys.add(sessionKey);
  final contribution = bucket.contributions.putIfAbsent(
    exerciseName,
    _ActionContribution.new,
  );
  contribution.weightedSets += weightedSets;
  contribution.tonnage += weightedTonnage;
}

MuscleVolumeStatus _statusFor(double sets, double minSets, double maxSets) {
  if (sets < minSets) return MuscleVolumeStatus.low;
  if (sets > maxSets) return MuscleVolumeStatus.high;
  return MuscleVolumeStatus.balanced;
}

MuscleVolumeTrend _trendFor(double delta) {
  if (delta > .5) return MuscleVolumeTrend.up;
  if (delta < -.5) return MuscleVolumeTrend.down;
  return MuscleVolumeTrend.stable;
}

String normalizeMuscleName(String value) {
  if (value.isEmpty) return '';
  switch (value) {
    case 'pectorals':
    case 'upper_pectorals':
      return '胸';
    case 'back':
    case 'upper_back':
    case 'latissimus_dorsi':
    case 'lower_back':
    case 'spine':
    case 'trapezius':
    case 'rhomboids':
      return '背';
    case 'deltoids':
    case 'rear_deltoids':
    case 'rotator_cuff':
    case 'levator_scapulae':
    case 'serratus_anterior':
      return '肩';
    case 'biceps':
    case 'brachialis':
      return '肱二头';
    case 'triceps':
      return '肱三头';
    case 'quadriceps':
      return '股四头';
    case 'hamstrings':
      return '腘绳肌';
    case 'glutes':
    case 'abductors':
    case 'adductors':
    case 'groin':
      return '臀';
    case 'core':
    case 'abdominals':
    case 'lower_abdominals':
    case 'obliques':
    case 'hip_flexors':
      return '核心';
    case 'calves':
    case 'soleus':
    case 'shins':
    case 'ankles':
    case 'ankle_stabilizers':
    case 'feet':
      return '小腿';
    case 'forearms':
    case 'grip_muscles':
    case 'hands':
    case 'wrists':
    case 'wrist_extensors':
    case 'wrist_flexors':
      return '前臂';
    case 'cardiovascular_system':
      return '心肺';
    case 'sternocleidomastoid':
      return '颈';
  }
  if (value.contains('胸')) return '胸';
  if (value.contains('背') || value.contains('斜方')) return '背';
  if (value.contains('肩') || value.contains('三角')) return '肩';
  if (value.contains('二头')) return '肱二头';
  if (value.contains('三头')) return '肱三头';
  if (value.contains('股四')) return '股四头';
  if (value.contains('腘绳') || value.contains('腿后')) return '腘绳肌';
  if (value.contains('臀')) return '臀';
  if (value.contains('核心') || value.contains('腹')) return '核心';
  if (value.contains('小腿') || value.contains('腓肠') || value.contains('比目鱼')) {
    return '小腿';
  }
  return value;
}

DateTime? _tryParseDate(String value) {
  final parsed = DateTime.tryParse(value);
  return parsed == null ? null : _dateOnly(parsed);
}

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

class _MuscleBucket {
  _MuscleBucket(this.muscle);

  final String muscle;
  double weightedSets = 0;
  double tonnage = 0;
  final Set<String> sessionKeys = {};
  final Map<String, _ActionContribution> contributions = {};
}

class _ActionContribution {
  double weightedSets = 0;
  double tonnage = 0;
}
