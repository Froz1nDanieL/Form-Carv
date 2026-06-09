import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../models/auth.dart';
import '../models/exercise.dart';
import '../models/workout.dart';

class FormCarvApi {
  FormCarvApi({Dio? dio, ApiClient? client})
    : _client = client ?? ApiClient.instance,
      _dio = dio ?? (client ?? ApiClient.instance).dio;

  final ApiClient _client;
  final Dio _dio;

  Future<AuthResponse> register({
    required String username,
    required String password,
    String? displayName,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'username': username,
        'password': password,
        if (displayName != null && displayName.trim().isNotEmpty)
          'displayName': displayName.trim(),
      },
    );
    final auth = AuthResponse.fromJson(response.data ?? {});
    await _client.tokenStore.save(auth.token);
    return auth;
  }

  Future<AuthResponse> login({
    required String username,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {'username': username, 'password': password},
    );
    final auth = AuthResponse.fromJson(response.data ?? {});
    await _client.tokenStore.save(auth.token);
    return auth;
  }

  Future<UserResponse> me() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/auth/me');
    return UserResponse.fromJson(response.data ?? {});
  }

  Future<void> logout() async {
    try {
      await _dio.post<void>('/api/auth/logout');
    } finally {
      await _client.tokenStore.clear();
    }
  }

  Future<bool> hasStoredToken() async {
    return (await _client.tokenStore.read()) != null;
  }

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
