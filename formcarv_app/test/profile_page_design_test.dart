import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mesh_gradient/mesh_gradient.dart';

import 'package:formcarv_app/app/app_colors.dart';
import 'package:formcarv_app/app/theme.dart';
import 'package:formcarv_app/app/ui_components.dart';
import 'package:formcarv_app/main.dart';
import 'package:formcarv_app/models/auth.dart';
import 'package:formcarv_app/services/formcarv_api.dart';

class _ProfileFakeApi extends FormCarvApi {
  @override
  Future<bool> smsVerificationEnabled() async => false;
}

const _profileUser = UserResponse(
  id: 1,
  username: 'tester',
  displayName: '测试用户',
  goal: 'MUSCLE_GAIN',
);

void main() {
  testWidgets('profile recreates the selected account layout and brand mesh', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProfilePage(onLogout: () async {}),
      ),
    );

    final backgroundFinder = find.byKey(
      const ValueKey('profile-mesh-gradient-background'),
    );
    expect(backgroundFinder, findsOneWidget);
    final background = tester.widget<MeshGradient>(backgroundFinder);
    expect(background.points, hasLength(6));
    expect(background.child, isNotNull);
    expect(tester.getSize(backgroundFinder).height, inInclusiveRange(338, 422));

    final fadeFinder = find.byKey(const ValueKey('profile-gradient-fade'));
    final fade = tester.widget<DecoratedBox>(fadeFinder);
    final fadeGradient = (fade.decoration as BoxDecoration).gradient;
    expect(fadeGradient, isA<LinearGradient>());
    expect((fadeGradient! as LinearGradient).colors.last, AppColors.surface);
    expect(tester.getSize(fadeFinder).height, closeTo(844 * 0.46, 1));

    expect(find.text('增肌计划'), findsOneWidget);
    expect(find.text('肌刻用户'), findsOneWidget);
    expect(find.text('管理个人资料'), findsOneWidget);
    expect(find.text('当前目标'), findsOneWidget);
    expect(find.text('增肌进阶'), findsOneWidget);
    expect(find.text('账户与数据'), findsOneWidget);

    for (final key in [
      'profile-quick-training',
      'profile-quick-nutrition',
      'profile-quick-body',
      'profile-quick-summary',
    ]) {
      expect(find.byKey(ValueKey(key)), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile cards are rounded, bordered, and shadow free', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProfilePage(onLogout: () async {}),
      ),
    );

    for (final key in [
      'profile-goal-card',
      'profile-quick-training',
      'profile-quick-nutrition',
      'profile-quick-body',
      'profile-quick-summary',
    ]) {
      final keyedFinder = find.byKey(ValueKey(key));
      final keyedWidget = tester.widget(keyedFinder);
      final container = keyedWidget is Container
          ? keyedWidget
          : tester.widget<Container>(
              find
                  .descendant(of: keyedFinder, matching: find.byType(Container))
                  .first,
            );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(28));
      expect(decoration.border, isA<Border>());
      expect(decoration.boxShadow, isNull);
    }
  });

  testWidgets('profile keeps the lower account section visible at phone size', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProfilePage(onLogout: () async {}),
      ),
    );

    expect(
      tester.getSize(find.byKey(const ValueKey('profile-goal-card'))).height,
      lessThanOrEqualTo(128),
    );
    final quickSurface = find
        .descendant(
          of: find.byKey(const ValueKey('profile-quick-training')),
          matching: find.byType(Container),
        )
        .first;
    expect(tester.getSize(quickSurface).height, lessThanOrEqualTo(118));
    expect(tester.getTopLeft(find.text('账户与数据')).dy, lessThan(730));
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile remains readable at compact 2x text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProfilePage(onLogout: () async {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('肌刻用户'), findsOneWidget);
    expect(find.text('训练频率'), findsOneWidget);
    expect(find.text('饮食偏好'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile keeps the existing logout callback wired', (
    tester,
  ) async {
    var loggedOut = false;
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProfilePage(onLogout: () async => loggedOut = true),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('退出登录'),
      300,
      scrollable: find.byType(Scrollable),
    );
    await tester.tap(find.text('退出登录'));
    await tester.pump();

    expect(loggedOut, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile editors use compact iOS controls without overflow', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(() {
      tester.binding.setSurfaceSize(null);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    });

    final api = _ProfileFakeApi();
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: ProfileEditPage(api: api, user: _profileUser, onSaved: (_) {}),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(DropdownButtonFormField), findsNothing);
    expect(
      find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(AppGroupedSection),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: AccountSecurityPage(
          api: api,
          user: _profileUser,
          onSaved: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(
      find.ancestor(
        of: find.byType(TextField),
        matching: find.byType(AppGroupedSection),
      ),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
