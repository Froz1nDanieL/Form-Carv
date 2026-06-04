import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../models/exercise.dart';
import '../models/workout.dart';

class FormCarvApi {
  FormCarvApi({Dio? dio}) : _dio = dio ?? ApiClient.instance.dio;

  final Dio _dio;

  Future<String> health() async {
    final response = await _dio.get<String>('/api/health');
    return response.data ?? '';
  }

  Future<List<Exercise>> getExercises({
    String? keyword,
    String? category,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/exercises',
      queryParameters: {
        if (keyword != null && keyword.trim().isNotEmpty)
          'keyword': keyword.trim(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim(),
      },
    );
    return (response.data ?? [])
        .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<WorkoutResponse> createWorkout(CreateWorkoutRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/workouts',
      data: request.toJson(),
    );
    return WorkoutResponse.fromJson(response.data ?? {});
  }

  Future<List<WorkoutResponse>> getWorkouts() async {
    final response = await _dio.get<List<dynamic>>('/api/workouts');
    return (response.data ?? [])
        .map((item) => WorkoutResponse.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<WorkoutResponse> getWorkout(int id) async {
    final response = await _dio.get<Map<String, dynamic>>('/api/workouts/$id');
    return WorkoutResponse.fromJson(response.data ?? {});
  }
}
