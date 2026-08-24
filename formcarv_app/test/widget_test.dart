// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/core/auth/token_store.dart';
import 'package:formcarv_app/models/auth.dart';
import 'package:formcarv_app/models/exercise.dart';
import 'package:formcarv_app/models/workout.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

class FakeFormCarvApi extends FormCarvApi {
  @override
  Future<ExerciseTaxonomy> getExerciseTaxonomy() async => ExerciseTaxonomy(
    bodyParts: const [],
    equipment: const [],
    muscles: const [],
  );

  @override
  Future<bool> hasStoredToken() async => true;

  @override
  Future<UserResponse?> cachedUser() async => null;

  @override
  Future<UserResponse> me() async {
    return const UserResponse(id: 1, username: 'tester', displayName: 'Tester');
  }

  @override
  Future<String> health() async => 'FormCarv Server Running';

  @override
  Future<List<Exercise>> getExercises({
    String? keyword,
    String? bodyPart,
    int? cursor,
    int? limit,
  }) async {
    return const [];
  }

  @override
  Future<List<WorkoutResponse>> getWorkouts() async {
    return const [];
  }
}

class SignedOutFakeFormCarvApi extends FakeFormCarvApi {
  bool loginCalled = false;

  @override
  Future<bool> hasStoredToken() async => false;

  @override
  Future<AuthResponse> login({
    required String identifier,
    required String password,
  }) async {
    loginCalled = true;
    return const AuthResponse(
      token: AuthToken(tokenName: 'Authorization', tokenValue: 'token'),
      user: UserResponse(id: 1, username: 'legacy', displayName: 'Legacy'),
    );
  }
}

void main() {
  testWidgets('FormCarv shell renders bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(FormCarvApp(api: FakeFormCarvApi()));
    await tester.pumpAndSettle();

    expect(find.text('FormCarv 肌刻'), findsOneWidget);
    expect(find.text('训练'), findsOneWidget);
    expect(find.text('饮食'), findsOneWidget);
  });

  testWidgets('auth page fits a compact mobile viewport', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(FormCarvApp(api: SignedOutFakeFormCarvApi()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.bySemanticsLabel('FormCarv logo'), findsOneWidget);
    expect(find.text('登录'), findsOneWidget);
    expect(find.text('注册'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('注册'));
    await tester.pumpAndSettle();

    expect(find.text('用户名'), findsOneWidget);
    expect(find.text('密码'), findsOneWidget);
    expect(find.text('昵称'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final usernameField = find.byType(TextFormField).first;
    await tester.enterText(usernameField, 'formcarv_user');
    await tester.pump();
    final hintOpacity = find.ancestor(
      of: find.text('用户名'),
      matching: find.byType(AnimatedOpacity),
    );
    expect(
      tester
          .widgetList<AnimatedOpacity>(hintOpacity)
          .any((widget) => widget.opacity == 0),
      isTrue,
    );
  });

  testWidgets('login accepts a legacy six-character password', (tester) async {
    final api = SignedOutFakeFormCarvApi();
    await tester.pumpWidget(FormCarvApp(api: api));
    await tester.pump();
    await tester.tap(find.text('登录'));
    await tester.pump();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'legacy');
    await tester.enterText(fields.at(1), '123456');
    await tester.tap(find.text('进入训练'));
    await tester.pump();

    expect(api.loginCalled, isTrue);
  });
}
