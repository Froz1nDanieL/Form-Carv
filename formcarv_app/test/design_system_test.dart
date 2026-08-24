import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:formcarv_app/app/app_colors.dart';
import 'package:formcarv_app/app/system_ui.dart';
import 'package:formcarv_app/app/theme.dart';
import 'package:formcarv_app/app/ui_components.dart';
import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

void main() {
  test(
    'design tokens use the approved FormCarv palette and rounded geometry',
    () {
      expect(AppColors.background, const Color(0xFFFFFFFF));
      expect(AppColors.surface, const Color(0xFFFFFFFF));
      expect(AppColors.surfaceMuted, const Color(0xFFF1F4F4));
      expect(AppColors.textPrimary, const Color(0xFF101415));
      expect(AppColors.textSecondary, const Color(0xFF626A6A));
      expect(AppColors.border, const Color(0xFFE2E7E7));
      expect(AppColors.primary, const Color(0xFF004953));
      expect(AppColors.accent, const Color(0xFF008B8B));
      expect(AppColors.accentSoft, const Color(0xFFE2F1F1));

      expect(AppRadius.button, 999);
      expect(AppRadius.card, greaterThanOrEqualTo(24));
      expect(AppRadius.panel, greaterThanOrEqualTo(AppRadius.card));
    },
  );

  test(
    'theme keeps primary actions capsule-shaped and typography restrained',
    () {
      final theme = buildAppTheme();
      final shape = theme.filledButtonTheme.style?.shape?.resolve({});

      expect(shape, isA<StadiumBorder>());
      expect(theme.textTheme.bodyLarge?.fontSize, 17);
      expect(
        theme.textTheme.headlineSmall?.fontWeight?.value,
        lessThanOrEqualTo(FontWeight.w700.value),
      );
    },
  );

  test('input borders stay black in every interaction state', () {
    final inputTheme = buildAppTheme().inputDecorationTheme;
    final borders = [
      inputTheme.border,
      inputTheme.enabledBorder,
      inputTheme.focusedBorder,
      inputTheme.errorBorder,
      inputTheme.focusedErrorBorder,
      inputTheme.disabledBorder,
    ];

    expect(inputTheme.filled, isFalse);
    for (final border in borders) {
      expect(border, isA<OutlineInputBorder>());
      final outline = border! as OutlineInputBorder;
      expect(outline.borderSide, const BorderSide(color: Colors.black));
      expect(outline.borderRadius, BorderRadius.circular(AppRadius.input));
    }
  });

  test('android host keeps light content behind transparent system bars', () {
    for (final path in [
      'android/app/src/main/res/values/styles.xml',
      'android/app/src/main/res/values-night/styles.xml',
    ]) {
      final styles = File(path).readAsStringSync();

      expect(
        styles,
        contains(
          '<item name="android:statusBarColor">@android:color/transparent</item>',
        ),
      );
      expect(
        styles,
        contains('<item name="android:windowLightStatusBar">true</item>'),
      );
    }
  });

  test(
    'runtime system bars stay transparent without a gray contrast scrim',
    () {
      const style = AppSystemUi.overlayStyle;

      expect(style.statusBarColor, Colors.transparent);
      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.statusBarBrightness, Brightness.light);
      expect(style.systemStatusBarContrastEnforced, isFalse);
      expect(style.systemNavigationBarColor, Colors.white);
      expect(style.systemNavigationBarContrastEnforced, isFalse);
    },
  );

  testWidgets('white grouped surfaces keep a visible flat border', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(body: AppGroupedSection(child: Text('内容'))),
      ),
    );

    final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox).last);
    final decoration = box.decoration as BoxDecoration;

    expect(decoration.boxShadow, isNull);
    expect(decoration.border, isA<Border>());
    expect((decoration.border! as Border).top.color, AppColors.border);
  });

  testWidgets('today highlight stays on the same date baseline', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: HomePage(
          api: FormCarvApi(),
          onStartWorkout: () {},
          onOpenNutrition: () {},
          onOpenProfile: () {},
        ),
      ),
    );

    final previous = tester.getCenter(
      find.byKey(const ValueKey('home-week-date-19')),
    );
    final today = tester.getCenter(
      find.byKey(const ValueKey('home-week-date-20')),
    );
    final next = tester.getCenter(
      find.byKey(const ValueKey('home-week-date-21')),
    );

    expect(today.dy, closeTo(previous.dy, .1));
    expect(today.dy, closeTo(next.dy, .1));
    expect(find.text('今天'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
