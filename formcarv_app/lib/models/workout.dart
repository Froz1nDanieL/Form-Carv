class CreateWorkoutRequest {
  const CreateWorkoutRequest({
    required this.title,
    required this.workoutDate,
    required this.durationMinutes,
    required this.notes,
    required this.exercises,
  });

  final String title;
  final String workoutDate;
  final int? durationMinutes;
  final String notes;
  final List<WorkoutExerciseRequest> exercises;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'workoutDate': workoutDate,
      'durationMinutes': durationMinutes,
      'notes': notes,
      'exercises': exercises.map((exercise) => exercise.toJson()).toList(),
    };
  }
}

class WorkoutExerciseRequest {
  const WorkoutExerciseRequest({
    required this.exerciseId,
    required this.exerciseName,
    required this.orderIndex,
    required this.sets,
  });

  final int exerciseId;
  final String exerciseName;
  final int orderIndex;
  final List<WorkoutSetRequest> sets;

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'orderIndex': orderIndex,
      'sets': sets.map((set) => set.toJson()).toList(),
    };
  }
}

class WorkoutSetRequest {
  const WorkoutSetRequest({
    required this.setIndex,
    required this.weight,
    required this.reps,
    required this.rpe,
    required this.isWarmup,
  });

  final int setIndex;
  final double? weight;
  final int? reps;
  final double? rpe;
  final bool isWarmup;

  Map<String, dynamic> toJson() {
    return {
      'setIndex': setIndex,
      'weight': weight,
      'reps': reps,
      'rpe': rpe,
      'isWarmup': isWarmup,
    };
  }
}

class WorkoutResponse {
  const WorkoutResponse({
    required this.id,
    required this.title,
    required this.workoutDate,
    required this.durationMinutes,
    required this.notes,
    required this.createdAt,
    required this.exercises,
  });

  final int id;
  final String title;
  final String workoutDate;
  final int? durationMinutes;
  final String notes;
  final String createdAt;
  final List<WorkoutExerciseResponse> exercises;

  factory WorkoutResponse.fromJson(Map<String, dynamic> json) {
    return WorkoutResponse(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? '',
      workoutDate: json['workoutDate'] as String? ?? '',
      durationMinutes: (json['durationMinutes'] as num?)?.toInt(),
      notes: json['notes'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      exercises: (json['exercises'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                WorkoutExerciseResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class WorkoutExerciseResponse {
  const WorkoutExerciseResponse({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.orderIndex,
    required this.sets,
  });

  final int id;
  final int? exerciseId;
  final String exerciseName;
  final int orderIndex;
  final List<WorkoutSetResponse> sets;

  factory WorkoutExerciseResponse.fromJson(Map<String, dynamic> json) {
    return WorkoutExerciseResponse(
      id: (json['id'] as num).toInt(),
      exerciseId: (json['exerciseId'] as num?)?.toInt(),
      exerciseName: json['exerciseName'] as String? ?? '',
      orderIndex: (json['orderIndex'] as num?)?.toInt() ?? 0,
      sets: (json['sets'] as List<dynamic>? ?? [])
          .map(
            (item) => WorkoutSetResponse.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}

class WorkoutSetResponse {
  const WorkoutSetResponse({
    required this.id,
    required this.setIndex,
    required this.weight,
    required this.reps,
    required this.rpe,
    required this.isWarmup,
  });

  final int id;
  final int setIndex;
  final double? weight;
  final int? reps;
  final double? rpe;
  final bool isWarmup;

  factory WorkoutSetResponse.fromJson(Map<String, dynamic> json) {
    return WorkoutSetResponse(
      id: (json['id'] as num).toInt(),
      setIndex: (json['setIndex'] as num?)?.toInt() ?? 0,
      weight: (json['weight'] as num?)?.toDouble(),
      reps: (json['reps'] as num?)?.toInt(),
      rpe: (json['rpe'] as num?)?.toDouble(),
      isWarmup: json['isWarmup'] as bool? ?? false,
    );
  }
}
