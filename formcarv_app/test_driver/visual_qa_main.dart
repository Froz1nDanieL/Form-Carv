import 'package:flutter/material.dart';

import 'package:formcarv_app/app/theme.dart';
import 'package:formcarv_app/formcarv.dart';
import 'package:formcarv_app/models/exercise.dart';
import 'package:formcarv_app/models/workout.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

void main() {
  final initialTab = int.tryParse(Uri.base.queryParameters['tab'] ?? '') ?? 0;
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: MainShell(
        api: _VisualQaApi(),
        onLogout: () async {},
        initialIndex: initialTab,
      ),
    ),
  );
}

class _VisualQaApi extends FormCarvApi {
  @override
  Future<ExerciseTaxonomy> getExerciseTaxonomy() async => ExerciseTaxonomy(
    bodyParts: const [],
    equipment: const [],
    muscles: const [],
  );

  @override
  Future<List<Exercise>> getExercises({
    String? keyword,
    String? bodyPart,
    int? cursor,
    int? limit,
  }) async {
    return [];
  }

  @override
  Future<List<WorkoutResponse>> getWorkouts() async {
    return [];
  }
}
