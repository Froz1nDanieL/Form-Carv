import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/models/auth.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

void main() {
  testWidgets('keeps cached session when background refresh is offline', (
    tester,
  ) async {
    final api = _OfflineApi();
    await tester.pumpWidget(MaterialApp(home: AuthGate(api: api)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(MainShell), findsOneWidget);
    expect(api.logoutCalls, 0);
  });
}

class _OfflineApi extends FormCarvApi {
  int logoutCalls = 0;

  @override
  Future<bool> hasStoredToken() async => true;

  @override
  Future<UserResponse?> cachedUser() async =>
      const UserResponse(id: 1, username: 'runner', displayName: '跑者');

  @override
  Future<UserResponse> me() async => throw DioException(
    requestOptions: RequestOptions(path: '/api/auth/me'),
    type: DioExceptionType.connectionError,
  );

  @override
  Future<void> logout() async {
    logoutCalls++;
  }
}
