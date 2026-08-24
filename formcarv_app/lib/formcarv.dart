import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mesh_gradient/mesh_gradient.dart';

import 'app/app_colors.dart';
import 'app/system_ui.dart';
import 'app/theme.dart';
import 'app/ui_components.dart';
import 'models/auth.dart';
import 'models/exercise.dart';
import 'models/workout.dart';
import 'services/formcarv_api.dart';
import 'services/muscle_volume_analysis.dart';

part 'features/auth/auth_page.dart';
part 'features/shell/main_shell.dart';
part 'features/home/home_page.dart';
part 'features/training/training_hub_page.dart';
part 'features/nutrition/nutrition_page.dart';
part 'features/profile/profile_page.dart';
part 'features/profile/profile_edit_pages.dart';
part 'features/training/muscle_analysis_page.dart';
part 'features/training/exercise_pages.dart';
part 'features/training/workout_pages.dart';

class FormCarvApp extends StatelessWidget {
  FormCarvApp({super.key, FormCarvApi? api}) : api = api ?? FormCarvApi();

  final FormCarvApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FormCarv 肌刻',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: AppSystemUi.overlayStyle,
        child: child ?? const SizedBox.shrink(),
      ),
      home: AuthGate(api: api),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.api});

  final FormCarvApi api;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _loading = true;
  UserResponse? _user;

  @override
  void initState() {
    super.initState();
    widget.api.onUnauthorized = _handleUnauthorized;
    _restoreSession();
  }

  @override
  void dispose() {
    widget.api.onUnauthorized = null;
    super.dispose();
  }

  Future<void> _restoreSession() async {
    if (!await widget.api.hasStoredToken()) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final cached = await widget.api.cachedUser();
    if (cached != null && mounted) {
      setState(() {
        _user = cached;
        _loading = false;
      });
    }
    try {
      final user = await widget.api.me();
      if (!mounted) {
        return;
      }
      setState(() {
        _user = user;
        _loading = false;
      });
    } catch (_) {
      if (mounted && cached == null) setState(() => _loading = false);
    }
  }

  void _handleUnauthorized() {
    if (mounted) setState(() => _user = null);
  }

  void _handleAuth(AuthResponse auth) {
    setState(() => _user = auth.user);
  }

  void _handleUserChanged(UserResponse user) {
    setState(() => _user = user);
  }

  Future<void> _handleLogout() async {
    await widget.api.logout();
    if (!mounted) {
      return;
    }
    setState(() => _user = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_user == null) {
      return AuthPage(api: widget.api, onAuthenticated: _handleAuth);
    }
    return MainShell(
      api: widget.api,
      user: _user!,
      onUserChanged: _handleUserChanged,
      onLogout: _handleLogout,
    );
  }
}
