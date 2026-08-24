import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/models/auth.dart';
import 'package:formcarv_app/models/exercise.dart';
import 'package:formcarv_app/models/workout.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

class _ResponsiveFakeApi extends FormCarvApi {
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
    return const UserResponse(id: 1, username: 'tester', displayName: '测试用户');
  }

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
  Future<List<WorkoutResponse>> getWorkouts() async => const [];
}

void main() {
  testWidgets('all primary tabs fit a compact viewport at 1.3x text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(FormCarvApp(api: _ResponsiveFakeApi()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    for (final label in ['训练', '饮食', '我的', '首页']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$label 页面发生布局溢出');
    }
  });

  testWidgets('home keeps the weekly calendar readable at 2x text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(FormCarvApp(api: _ResponsiveFakeApi()));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -520));
    await tester.pumpAndSettle();

    expect(find.text('今天'), findsOneWidget);
    expect(find.text('20'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home remains constrained on a wide viewport', (tester) async {
    await tester.binding.setSurfaceSize(const Size(768, 1024));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(FormCarvApp(api: _ResponsiveFakeApi()));
    await tester.pumpAndSettle();

    expect(find.text('胸部 + 三头'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
