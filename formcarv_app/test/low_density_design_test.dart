import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:formcarv_app/app/app_colors.dart';
import 'package:formcarv_app/app/theme.dart';
import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/models/auth.dart';
import 'package:formcarv_app/models/exercise.dart';
import 'package:formcarv_app/models/workout.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

class _LowDensityFakeApi extends FormCarvApi {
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

  @override
  Future<WorkoutResponse> getWorkout(int id) async {
    return const WorkoutResponse(
      id: 1,
      title: '胸部训练',
      workoutDate: '2026-08-21',
      durationMinutes: 60,
      notes: '',
      createdAt: '',
      exercises: [],
    );
  }
}

void main() {
  testWidgets('home exposes one training status and one nutrition summary', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: HomePage(
          api: _LowDensityFakeApi(),
          onStartWorkout: () {},
          onOpenNutrition: () {},
          onOpenProfile: () {},
        ),
      ),
    );

    expect(find.text('8 个动作\n预计 60 分钟'), findsNothing);
    expect(find.text('预计 60 分钟'), findsOneWidget);
    expect(find.text('118 / 160 g'), findsNothing);
    expect(find.text('本周还未记录体重和围度'), findsNothing);
  });

  testWidgets('training root opens with a lightweight workout launcher', (
    tester,
  ) async {
    await tester.pumpWidget(FormCarvApp(api: _LowDensityFakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('训练').last);
    await tester.pumpAndSettle();

    expect(find.text('记录训练、浏览动作、回顾历史和查看肌群分析。'), findsNothing);
    expect(find.text('训练标题'), findsNothing);
    expect(find.text('添加动作'), findsNothing);
    expect(find.text('开始训练'), findsOneWidget);
  });

  testWidgets('nutrition and profile keep secondary details out of rows', (
    tester,
  ) async {
    await tester.pumpWidget(FormCarvApp(api: _LowDensityFakeApi()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('饮食').last);
    await tester.pumpAndSettle();

    expect(find.text('记录真实食物，盯住热量、蛋白质和恢复节奏。'), findsNothing);
    expect(find.text('鸡胸肉 + 鸡蛋 + 全麦面包'), findsNothing);
    expect(find.text('糙米饭 + 鸡胸肉 + 西兰花'), findsNothing);

    await tester.tap(find.text('我的').last);
    await tester.pumpAndSettle();

    expect(find.text('4 次/周'), findsNothing);
    expect(find.text('高蛋白'), findsNothing);
    expect(find.text('性别、年龄、身高和当前体重'), findsNothing);
    expect(find.text('训练、饮食和身体数据'), findsNothing);
  });

  testWidgets('visible icons use only monochrome colors', (tester) async {
    await tester.pumpWidget(FormCarvApp(api: _LowDensityFakeApi()));
    await tester.pumpAndSettle();

    final allowed = {
      AppColors.textPrimary,
      AppColors.textSecondary,
      AppColors.textTertiary,
      AppColors.surface,
    };

    void expectMonochromeIcons() {
      for (final icon in tester.widgetList<Icon>(find.byType(Icon))) {
        if (icon.color != null) {
          expect(
            allowed,
            contains(icon.color),
            reason: '${icon.icon} 使用了非单色图标颜色 ${icon.color}',
          );
        }
      }
    }

    expectMonochromeIcons();
    for (final label in ['训练', '饮食', '我的']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expectMonochromeIcons();
    }
  });

  testWidgets('training hero reserves breathing room at supported sizes', (
    tester,
  ) async {
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    for (final configuration in [
      (const Size(320, 568), 1.0),
      (const Size(390, 844), 1.3),
      (const Size(390, 844), 2.0),
    ]) {
      await tester.binding.setSurfaceSize(configuration.$1);
      tester.platformDispatcher.textScaleFactorTestValue = configuration.$2;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme(),
          home: HomePage(
            api: _LowDensityFakeApi(),
            onStartWorkout: () {},
            onOpenNutrition: () {},
            onOpenProfile: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final hero = find
          .ancestor(of: find.text('今日训练'), matching: find.byType(Material))
          .first;
      final button = find.widgetWithText(FilledButton, '开始训练');
      final heroRect = tester.getRect(hero);
      final buttonRect = tester.getRect(button);

      expect(heroRect.height, greaterThanOrEqualTo(252));
      expect(buttonRect.bottom, lessThanOrEqualTo(heroRect.bottom - 16));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('workout detail uses controls without a page header title', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: WorkoutDetailPage(workoutId: 1, api: _LowDensityFakeApi()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('训练详情'), findsNothing);
    expect(find.byIcon(LucideIcons.arrowLeft), findsOneWidget);
    expect(find.text('胸部训练'), findsOneWidget);
  });
}
