import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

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
  ExerciseTaxonomy? _exerciseTaxonomy;

  Future<AuthResponse> register({
    required String username,
    required String password,
    required String email,
    required String emailCode,
    String? displayName,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'username': username,
        'password': password,
        'email': email.trim(),
        'emailCode': emailCode.trim(),
        if (displayName != null && displayName.trim().isNotEmpty)
          'displayName': displayName.trim(),
      },
    );
    final auth = AuthResponse.fromJson(response.data ?? {});
    await _client.tokenStore.saveSession(auth.token, auth.user.toJson());
    return auth;
  }

  Future<AuthResponse> login({
    required String identifier,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {'identifier': identifier, 'password': password},
    );
    final auth = AuthResponse.fromJson(response.data ?? {});
    await _client.tokenStore.saveSession(auth.token, auth.user.toJson());
    return auth;
  }

  Future<void> requestRegistrationEmailCode(String email) {
    return _dio.post<void>(
      '/api/auth/register/email-code',
      data: {'email': email.trim()},
    );
  }

  Future<bool> smsVerificationEnabled() async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/auth/capabilities',
    );
    return response.data?['smsVerificationEnabled'] as bool? ?? false;
  }

  Future<void> requestPasswordResetCode({
    required String identifier,
    String channel = 'EMAIL',
  }) {
    return _dio.post<void>(
      '/api/auth/password-reset/code',
      data: {'identifier': identifier.trim(), 'channel': channel},
    );
  }

  Future<void> resetPassword({
    required String identifier,
    required String code,
    required String newPassword,
    String channel = 'EMAIL',
  }) {
    return _dio.post<void>(
      '/api/auth/password-reset',
      data: {
        'identifier': identifier.trim(),
        'channel': channel,
        'code': code.trim(),
        'newPassword': newPassword,
      },
    );
  }

  Future<UserResponse> me() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/auth/me');
    final user = UserResponse.fromJson(response.data ?? {});
    await _client.tokenStore.saveUser(user.toJson());
    return user;
  }

  Future<UserResponse?> cachedUser() async {
    final json = await _client.tokenStore.readUser();
    return json == null ? null : UserResponse.fromJson(json);
  }

  Future<UserResponse> updateProfile({
    String? displayName,
    String? goal,
    String? gender,
    int? birthYear,
    int? heightCm,
    String? trainingExperience,
    int? weeklyTrainingDays,
  }) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/api/users/me',
      data: {
        'displayName': displayName,
        'goal': goal,
        'gender': gender,
        'birthYear': birthYear,
        'heightCm': heightCm,
        'trainingExperience': trainingExperience,
        'weeklyTrainingDays': weeklyTrainingDays,
      },
    );
    final user = UserResponse.fromJson(response.data ?? {});
    await _client.tokenStore.saveUser(user.toJson());
    return user;
  }

  Future<void> requestEmailBindCode(String email) {
    return _dio.post<void>(
      '/api/users/me/email-code',
      data: {'email': email.trim()},
    );
  }

  Future<UserResponse> bindEmail({
    required String email,
    required String code,
    required String currentPassword,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/users/me/email',
      data: {
        'email': email.trim(),
        'code': code.trim(),
        'currentPassword': currentPassword,
      },
    );
    final user = UserResponse.fromJson(response.data ?? {});
    await _client.tokenStore.saveUser(user.toJson());
    return user;
  }

  Future<void> requestPhoneBindCode(String mainlandNumber) {
    return _dio.post<void>(
      '/api/users/me/phone-code',
      data: {'phoneE164': mainlandPhoneToE164(mainlandNumber)},
    );
  }

  Future<UserResponse> bindPhone({
    required String mainlandNumber,
    required String code,
    required String currentPassword,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/users/me/phone',
      data: {
        'phoneE164': mainlandPhoneToE164(mainlandNumber),
        'code': code.trim(),
        'currentPassword': currentPassword,
      },
    );
    final user = UserResponse.fromJson(response.data ?? {});
    await _client.tokenStore.saveUser(user.toJson());
    return user;
  }

  static String mainlandPhoneToE164(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final local = digits.startsWith('86') && digits.length == 13
        ? digits.substring(2)
        : digits;
    if (!RegExp(r'^1\d{10}$').hasMatch(local)) {
      throw const FormatException('请输入 11 位中国大陆手机号');
    }
    return '+86$local';
  }

  bool isUnauthorized(Object error) {
    if (error is! DioException) return false;
    final status = error.response?.statusCode;
    return status == 401 || status == 403;
  }

  set onUnauthorized(VoidCallback? callback) =>
      _client.onUnauthorized = callback;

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
    String? bodyPart,
    int? cursor,
    int? limit,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/api/exercises',
      queryParameters: {
        if (keyword != null && keyword.trim().isNotEmpty)
          'keyword': keyword.trim(),
        if (bodyPart != null && bodyPart.trim().isNotEmpty)
          'bodyPart': bodyPart.trim(),
        if (cursor != null) 'cursor': cursor,
        if (limit != null) 'limit': limit,
      },
    );
    return (response.data ?? [])
        .map((item) => Exercise.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<ExerciseTaxonomy> getExerciseTaxonomy() async {
    final cached = _exerciseTaxonomy;
    if (cached != null) return cached;
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/exercises/taxonomy',
    );
    return _exerciseTaxonomy = ExerciseTaxonomy.fromJson(response.data ?? {});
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
