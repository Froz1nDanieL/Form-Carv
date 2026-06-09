import 'dart:ui';

import 'package:flutter/material.dart';

import 'app/app_colors.dart';
import 'app/theme.dart';
import 'app/ui_components.dart';
import 'models/auth.dart';
import 'models/exercise.dart';
import 'models/workout.dart';
import 'services/formcarv_api.dart';

void main() {
  runApp(FormCarvApp());
}

class FormCarvApp extends StatelessWidget {
  FormCarvApp({super.key, FormCarvApi? api}) : api = api ?? FormCarvApi();

  final FormCarvApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FormCarv 肌刻',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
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
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    if (!await widget.api.hasStoredToken()) {
      setState(() => _loading = false);
      return;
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
      await widget.api.logout();
      if (!mounted) {
        return;
      }
      setState(() => _loading = false);
    }
  }

  void _handleAuth(AuthResponse auth) {
    setState(() => _user = auth.user);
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
    return MainShell(api: widget.api, onLogout: _handleLogout);
  }
}

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.api, required this.onAuthenticated});

  final FormCarvApi api;
  final ValueChanged<AuthResponse> onAuthenticated;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

enum _AuthView { login, register }

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();
  _AuthView? _activeView;
  bool _submitting = false;
  String? _error;

  bool get _registerMode => _activeView == _AuthView.register;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_activeView == null) {
      return;
    }
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final auth = _registerMode
          ? await widget.api.register(
              username: _usernameController.text.trim(),
              password: _passwordController.text,
              displayName: _displayNameController.text,
            )
          : await widget.api.login(
              username: _usernameController.text.trim(),
              password: _passwordController.text,
            );
      widget.onAuthenticated(auth);
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _error = _registerMode ? '注册失败' : '登录失败');
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _openAuth(_AuthView view) {
    setState(() {
      _activeView = view;
      _error = null;
    });
  }

  void _backToEntry() {
    setState(() {
      _activeView = null;
      _error = null;
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 700;
          final horizontalPadding = constraints.maxWidth < 480 ? 22.0 : 44.0;
          return SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Stack(
              children: [
                const _AuthBackdrop(),
                SafeArea(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      compact ? 18 : 34,
                      horizontalPadding,
                      compact ? 16 : 30,
                    ),
                    child: _activeView == null
                        ? _AuthEntryScreen(
                            compact: compact,
                            onLogin: () => _openAuth(_AuthView.login),
                            onRegister: () => _openAuth(_AuthView.register),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _AuthFormHeader(
                                registerMode: _registerMode,
                                onBack: _backToEntry,
                              ),
                              Expanded(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 414,
                                    ),
                                    child: AutofillGroup(
                                      child: _AuthPanel(
                                        compact: compact,
                                        formKey: _formKey,
                                        usernameController: _usernameController,
                                        passwordController: _passwordController,
                                        displayNameController:
                                            _displayNameController,
                                        registerMode: _registerMode,
                                        submitting: _submitting,
                                        error: _error,
                                        onSubmit: _submit,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AuthBackdrop extends StatefulWidget {
  const _AuthBackdrop();

  @override
  State<_AuthBackdrop> createState() => _AuthBackdropState();
}

class _AuthBackdropState extends State<_AuthBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = disableAnimations
            ? 0.0
            : Curves.easeInOut.transform(_controller.value);
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.lerp(Alignment.topLeft, Alignment.topRight, t)!,
              end: Alignment.lerp(
                Alignment.bottomRight,
                Alignment.bottomLeft,
                t,
              )!,
              colors: [
                Color.lerp(
                  const Color(0xFFF8F7F3),
                  AppColors.accentSoft,
                  t * .8,
                )!,
                Color.lerp(
                  const Color(0xFFEFF6F8),
                  const Color(0xFFE7F0E2),
                  t,
                )!,
                Color.lerp(const Color(0xFFF3F0EA), AppColors.surfaceMuted, t)!,
                Color.lerp(
                  const Color(0xFFEDE7DE),
                  const Color(0xFFDCE8D4),
                  t * .85,
                )!,
              ],
              stops: const [0, .34, .68, 1],
            ),
          ),
        );
      },
    );
  }
}

class _AuthEntryScreen extends StatelessWidget {
  const _AuthEntryScreen({
    required this.compact,
    required this.onLogin,
    required this.onRegister,
  });

  final bool compact;
  final VoidCallback onLogin;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: LogoPlaceholder()),
            SizedBox(height: compact ? 58 : 72),
            _AuthEntryButton(
              label: '登录',
              icon: Icons.arrow_forward_rounded,
              emphasis: true,
              onPressed: onLogin,
            ),
            SizedBox(height: compact ? 12 : 14),
            _AuthEntryButton(
              label: '注册',
              icon: Icons.person_add_alt_rounded,
              emphasis: false,
              onPressed: onRegister,
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassButtonSurface extends StatelessWidget {
  const _GlassButtonSurface({
    required this.child,
    required this.onPressed,
    required this.emphasis,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final baseColor = Colors.white.withValues(alpha: emphasis ? .42 : .3);
    return SizedBox(
      height: 56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.action.withValues(
                    alpha: emphasis ? .11 : .06,
                  ),
                  blurRadius: 26,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onPressed,
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AuthEntryButton extends StatelessWidget {
  const _AuthEntryButton({
    required this.label,
    required this.icon,
    required this.emphasis,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool emphasis;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = emphasis ? AppColors.action : AppColors.textPrimary;
    return _GlassButtonSurface(
      emphasis: emphasis,
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 19, color: foreground),
        ],
      ),
    );
  }
}

class _AuthSubmitButton extends StatelessWidget {
  const _AuthSubmitButton({
    required this.label,
    required this.icon,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return _GlassButtonSurface(
      emphasis: true,
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.action,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.action,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, size: 19, color: AppColors.action),
              ],
            ),
    );
  }
}

class _AuthFormHeader extends StatelessWidget {
  const _AuthFormHeader({required this.registerMode, required this.onBack});

  final bool registerMode;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: '返回',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        const Spacer(),
        Text(
          registerMode ? '创建账号' : '登录',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const Spacer(),
        const SizedBox(width: 48),
      ],
    );
  }
}

class _AuthPanel extends StatelessWidget {
  const _AuthPanel({
    required this.compact,
    required this.formKey,
    required this.usernameController,
    required this.passwordController,
    required this.displayNameController,
    required this.registerMode,
    required this.submitting,
    required this.error,
    required this.onSubmit,
  });

  final bool compact;
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController displayNameController;
  final bool registerMode;
  final bool submitting;
  final String? error;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 10 : 22),
      child: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _AuthTextField(
              controller: usernameController,
              label: '用户名',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: (value) {
                if (value == null || value.trim().length < 3) {
                  return '至少 3 个字符';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _AuthTextField(
              controller: passwordController,
              label: '密码',
              icon: Icons.lock_outline_rounded,
              obscureText: true,
              textInputAction: registerMode
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => onSubmit(),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return '至少 6 个字符';
                }
                return null;
              },
            ),
            if (registerMode)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _AuthTextField(
                  controller: displayNameController,
                  label: '昵称',
                  icon: Icons.badge_outlined,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.name],
                  onFieldSubmitted: (_) => onSubmit(),
                ),
              ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  error!,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
            SizedBox(height: compact ? 14 : 18),
            SizedBox(
              width: double.infinity,
              child: _AuthSubmitButton(
                label: registerMode ? '创建账号' : '进入训练',
                icon: registerMode
                    ? Icons.arrow_forward_rounded
                    : Icons.bolt_rounded,
                loading: submitting,
                onPressed: submitting ? null : onSubmit,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              registerMode ? '已有账号时可直接登录' : '注册后可同步长期训练记录',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onFieldSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.white.withValues(alpha: .62),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: radius),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(
            color: AppColors.action.withValues(alpha: .28),
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: AppColors.danger.withValues(alpha: .7)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
      ),
    );
  }
}

class LogoPlaceholder extends StatelessWidget {
  const LogoPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      width: 152,
      height: 152,
      fit: BoxFit.contain,
      semanticLabel: 'FormCarv logo',
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.api, required this.onLogout});

  final FormCarvApi api;
  final Future<void> Function() onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        api: widget.api,
        onLogout: widget.onLogout,
        onStartWorkout: () => setState(() => _index = 2),
      ),
      ExerciseListPage(api: widget.api),
      WorkoutStartPage(api: widget.api),
      WorkoutHistoryPage(api: widget.api),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _MainBottomNavBar(
        selectedIndex: _index,
        onSelected: (value) => setState(() => _index = value),
      ),
    );
  }
}

class _MainBottomNavBar extends StatelessWidget {
  const _MainBottomNavBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavItem(Icons.grid_view_rounded, '首页'),
    _NavItem(Icons.fitness_center_rounded, '动作'),
    _NavItem(Icons.add_chart_rounded, '训练'),
    _NavItem(Icons.history_rounded, '历史'),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _FlatNavButton(
                    item: _items[i],
                    selected: selectedIndex == i,
                    onTap: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _FlatNavButton extends StatelessWidget {
  const _FlatNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.accent : AppColors.textTertiary;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, color: color, size: 26),
              const SizedBox(height: 5),
              Text(
                item.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlatPageHeader extends StatelessWidget {
  const _FlatPageHeader({
    required this.title,
    required this.subtitle,
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(22, 18, 22, 0),
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // ignore: use_null_aware_elements
                if (leading != null) ...[leading!, const SizedBox(width: 10)],
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 38,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlatPanel extends StatelessWidget {
  const _FlatPanel({
    required this.child,
    this.color = AppColors.surface,
    this.padding = const EdgeInsets.all(20),
    this.margin,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: child,
    );
  }
}

class _FlatActionButton extends StatelessWidget {
  const _FlatActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.backgroundColor = AppColors.action,
    this.foregroundColor = AppColors.surface,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: loading ? null : onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: foregroundColor,
                  ),
                )
              else
                Icon(icon, size: 19, color: foregroundColor),
              const SizedBox(width: 8),
              Text(
                loading ? '保存中...' : label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FlatIconButton extends StatelessWidget {
  const _FlatIconButton({
    required this.icon,
    required this.onPressed,
    required this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.textPrimary),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.surfaceMuted,
        fixedSize: const Size(46, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}

InputDecoration _flatInputDecoration(String label, {IconData? icon}) {
  return InputDecoration(
    labelText: label,
    prefixIcon: icon == null ? null : Icon(icon),
    filled: true,
    fillColor: AppColors.surfaceMuted,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide.none,
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide.none,
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide.none,
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.api,
    required this.onLogout,
    required this.onStartWorkout,
  });

  final FormCarvApi api;
  final Future<void> Function() onLogout;
  final VoidCallback onStartWorkout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
        children: [
          _HomeTopBar(onLogout: onLogout),
          const SizedBox(height: 24),
          const Text(
            'FormCarv 肌刻',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 42,
              height: .98,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'formcarv.app/training',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.content_copy_rounded,
                size: 18,
                color: AppColors.textPrimary,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _HomePillAction(
                  icon: Icons.play_arrow_rounded,
                  label: '开始',
                  onTap: onStartWorkout,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _HomePillAction(
                  icon: Icons.fitness_center_rounded,
                  label: '动作库',
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _HomePillAction(
                  icon: Icons.query_stats_rounded,
                  label: '回顾',
                ),
              ),
            ],
          ),
          const SizedBox(height: 30),
          _TrainingHeroCard(onStartWorkout: onStartWorkout),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Expanded(
                child: _HomeMetricCard(
                  height: 176,
                  label: '本周训练',
                  value: '0',
                  unit: '次',
                  icon: Icons.local_fire_department_rounded,
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.action,
                  alignment: CrossAxisAlignment.start,
                ),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  children: [
                    _HomeMetricCard(
                      height: 82,
                      label: '训练容量',
                      value: '0',
                      unit: 'kg',
                      icon: Icons.stacked_bar_chart_rounded,
                      backgroundColor: AppColors.action,
                      foregroundColor: AppColors.surface,
                      compact: true,
                    ),
                    SizedBox(height: 12),
                    _HomeMetricCard(
                      height: 82,
                      label: '连续天数',
                      value: '0',
                      unit: '天',
                      icon: Icons.bolt_rounded,
                      backgroundColor: AppColors.sky,
                      foregroundColor: AppColors.action,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _FocusMuscleCard(),
        ],
      ),
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({required this.onLogout});

  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Row(
        children: [
          Image.asset(
            'assets/logo.png',
            width: 42,
            height: 42,
            fit: BoxFit.contain,
          ),
          const Spacer(),
          _HomeIconButton(
            tooltip: '分享',
            icon: Icons.ios_share_rounded,
            onPressed: () {},
          ),
          const SizedBox(width: 12),
          _HomeIconButton(
            tooltip: '退出登录',
            icon: Icons.logout_rounded,
            onPressed: onLogout,
          ),
        ],
      ),
    );
  }
}

class _HomeIconButton extends StatelessWidget {
  const _HomeIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, color: AppColors.textPrimary, size: 28),
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        fixedSize: const Size(46, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}

class _HomePillAction extends StatelessWidget {
  const _HomePillAction({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: AppColors.textPrimary),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrainingHeroCard extends StatelessWidget {
  const _TrainingHeroCard({required this.onStartWorkout});

  final VoidCallback onStartWorkout;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.action,
      borderRadius: BorderRadius.circular(30),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onStartWorkout,
        child: Container(
          height: 188,
          padding: const EdgeInsets.all(24),
          child: Stack(
            children: [
              Positioned(
                right: -8,
                top: -10,
                child: Icon(
                  Icons.directions_run_rounded,
                  size: 118,
                  color: AppColors.primary.withValues(alpha: .18),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Text(
                      '今日训练',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.action,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '记录每一次\n渐进超负荷',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppColors.surface,
                      fontSize: 30,
                      height: 1.04,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '重量、次数、RPE 都在这里沉淀。',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.surface.withValues(alpha: .72),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppColors.action,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeMetricCard extends StatelessWidget {
  const _HomeMetricCard({
    required this.height,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    this.compact = false,
    this.alignment = CrossAxisAlignment.start,
  });

  final double height;
  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool compact;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: EdgeInsets.all(compact ? 14 : 20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: alignment,
        children: [
          Row(
            children: [
              Icon(icon, color: foregroundColor, size: compact ? 20 : 24),
              const Spacer(),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: foregroundColor.withValues(alpha: .72),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: compact ? 30 : 54,
                  height: .88,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0,
                ),
              ),
              const SizedBox(width: 5),
              Padding(
                padding: EdgeInsets.only(bottom: compact ? 3 : 6),
                child: Text(
                  unit,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: foregroundColor.withValues(alpha: .76),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FocusMuscleCard extends StatelessWidget {
  const _FocusMuscleCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: AppColors.energy.withValues(alpha: .16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.accessibility_new_rounded,
              color: AppColors.energy,
              size: 30,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '重点肌群',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '待记录',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.more_horiz_rounded, color: AppColors.textPrimary),
        ],
      ),
    );
  }
}

class ExerciseListPage extends StatefulWidget {
  const ExerciseListPage({super.key, required this.api, this.pickMode = false});

  final FormCarvApi api;
  final bool pickMode;

  @override
  State<ExerciseListPage> createState() => _ExerciseListPageState();
}

class _ExerciseListPageState extends State<ExerciseListPage> {
  final _searchController = TextEditingController();
  final _categories = const ['', '胸部', '背部', '肩部', '腿部', '手臂'];
  String _category = '';
  late Future<List<Exercise>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Exercise>> _load() {
    return widget.api.getExercises(
      keyword: _searchController.text,
      category: _category,
    );
  }

  void _refresh() {
    setState(() => _future = _load());
  }

  void _openExercise(Exercise exercise) {
    if (widget.pickMode) {
      Navigator.of(context).pop(exercise);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ExerciseDetailPage(exercise: exercise)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _FlatPageHeader(
            title: widget.pickMode ? '选择动作' : '动作库',
            subtitle: widget.pickMode ? '挑选一个动作加入当前训练。' : '按肌群和器械快速找到训练动作。',
            leading: widget.pickMode
                ? _FlatIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: '返回',
                    onPressed: () => Navigator.of(context).maybePop(),
                  )
                : null,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration:
                  _flatInputDecoration(
                    '搜索动作或肌群',
                    icon: Icons.search_rounded,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close_rounded),
                      color: AppColors.textSecondary,
                      onPressed: () {
                        _searchController.clear();
                        _refresh();
                      },
                    ),
                  ),
              onSubmitted: (_) => _refresh(),
            ),
          ),
          SizedBox(
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return _CategoryPill(
                  label: Text(category.isEmpty ? '全部' : category),
                  selected: _category == category,
                  onTap: () {
                    setState(() {
                      _category = category;
                      _future = _load();
                    });
                  },
                );
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Exercise>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(message: '动作库加载失败', onRetry: _refresh);
                }
                final exercises = snapshot.data ?? [];
                if (exercises.isEmpty) {
                  return const EmptyState(title: '没有找到动作');
                }
                return RefreshIndicator(
                  color: AppColors.accent,
                  backgroundColor: AppColors.surface,
                  onRefresh: () async => _refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      return _ExerciseLibraryTile(
                        exercise: exercise,
                        index: index,
                        onTap: () => _openExercise(exercise),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.action : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: selected ? AppColors.surface : AppColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
            child: label,
          ),
        ),
      ),
    );
  }
}

class _ExerciseLibraryTile extends StatelessWidget {
  const _ExerciseLibraryTile({
    required this.exercise,
    required this.index,
    required this.onTap,
  });

  final Exercise exercise;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = [
      AppColors.surface,
      AppColors.accentSoft,
      AppColors.sky,
      AppColors.surfaceMuted,
    ];
    final color = colors[index % colors.length];
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.action,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.fitness_center_rounded,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.nameZh,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        MetaChip(label: exercise.primaryMuscle),
                        MetaChip(label: exercise.equipment),
                        MetaChip(label: exercise.difficulty),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
        children: [
          _FlatPageHeader(
            title: exercise.nameZh,
            subtitle: exercise.nameEn,
            padding: EdgeInsets.zero,
            leading: _FlatIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: '返回',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 24),
          _FlatPanel(
            padding: const EdgeInsets.all(22),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    MetaChip(label: exercise.category),
                    MetaChip(label: exercise.primaryMuscle),
                    MetaChip(label: exercise.equipment),
                    MetaChip(label: exercise.difficulty),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          InfoTile(label: '目标肌群', value: exercise.primaryMuscle),
          InfoTile(label: '辅助肌群', value: exercise.secondaryMuscles),
          InfoTile(label: '器械', value: exercise.equipment),
          InfoTile(label: '难度', value: exercise.difficulty),
          InfoTile(label: '动作说明', value: exercise.instructions),
          InfoTile(label: '常见错误', value: exercise.commonMistakes),
        ],
      ),
    );
  }
}

class WorkoutStartPage extends StatefulWidget {
  const WorkoutStartPage({super.key, required this.api});

  final FormCarvApi api;

  @override
  State<WorkoutStartPage> createState() => _WorkoutStartPageState();
}

class _WorkoutStartPageState extends State<WorkoutStartPage> {
  final _titleController = TextEditingController(text: '胸部训练');
  final _durationController = TextEditingController(text: '60');
  final _notesController = TextEditingController();
  final List<DraftWorkoutExercise> _exercises = [];
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _addExercise() async {
    final exercise = await Navigator.of(context).push<Exercise>(
      MaterialPageRoute(
        builder: (_) => ExerciseListPage(api: widget.api, pickMode: true),
      ),
    );
    if (exercise == null) {
      return;
    }
    setState(() {
      _exercises.add(
        DraftWorkoutExercise(
          exercise: exercise,
          orderIndex: _exercises.length + 1,
        ),
      );
    });
  }

  Future<void> _finishWorkout() async {
    if (_exercises.isEmpty) {
      _showSnack('请先添加至少一个动作');
      return;
    }
    setState(() => _saving = true);
    try {
      final request = CreateWorkoutRequest(
        title: _titleController.text.trim().isEmpty
            ? '训练记录'
            : _titleController.text.trim(),
        workoutDate: _formatDate(_date),
        durationMinutes: int.tryParse(_durationController.text.trim()),
        notes: _notesController.text.trim(),
        exercises: _exercises
            .map(
              (exercise) => WorkoutExerciseRequest(
                exerciseId: exercise.exercise.id,
                exerciseName: exercise.exercise.nameZh,
                orderIndex: exercise.orderIndex,
                sets: exercise.sets
                    .map(
                      (set) => WorkoutSetRequest(
                        setIndex: set.setIndex,
                        weight: set.weight,
                        reps: set.reps,
                        rpe: set.rpe,
                        isWarmup: set.isWarmup,
                      ),
                    )
                    .toList(),
              ),
            )
            .toList(),
      );
      await widget.api.createWorkout(request);
      if (!mounted) {
        return;
      }
      setState(() {
        _exercises.clear();
        _notesController.clear();
      });
      _showSnack('训练已保存');
    } catch (_) {
      _showSnack('保存失败，请确认后端已启动');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
        children: [
          const _FlatPageHeader(
            title: '开始训练',
            subtitle: '先选动作，再记录重量、次数和 RPE。',
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: 24),
          _FlatPanel(
            color: AppColors.surface,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: _flatInputDecoration(
                    '训练标题',
                    icon: Icons.edit_note_rounded,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _FlatActionButton(
                        label: _formatDate(_date),
                        icon: Icons.calendar_month_rounded,
                        onPressed: _pickDate,
                        backgroundColor: AppColors.accentSoft,
                        foregroundColor: AppColors.action,
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: _flatInputDecoration('分钟'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: _flatInputDecoration(
                    '备注',
                    icon: Icons.notes_rounded,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _FlatActionButton(
            label: '添加动作',
            icon: Icons.add_rounded,
            onPressed: _addExercise,
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.action,
          ),
          const SizedBox(height: 18),
          if (_exercises.isEmpty)
            const _FlatPanel(
              color: AppColors.sky,
              padding: EdgeInsets.all(24),
              child: Text(
                '还没有动作。添加一个动作后开始记录训练组。',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  height: 1.35,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            for (final exercise in _exercises)
              DraftExerciseCard(
                draft: exercise,
                onChanged: () => setState(() {}),
                onRemove: () => setState(() => _exercises.remove(exercise)),
              ),
          const SizedBox(height: 18),
          _FlatActionButton(
            label: '完成训练',
            icon: Icons.check_rounded,
            loading: _saving,
            onPressed: _finishWorkout,
          ),
        ],
      ),
    );
  }
}

class WorkoutHistoryPage extends StatefulWidget {
  const WorkoutHistoryPage({super.key, required this.api});

  final FormCarvApi api;

  @override
  State<WorkoutHistoryPage> createState() => _WorkoutHistoryPageState();
}

class _WorkoutHistoryPageState extends State<WorkoutHistoryPage> {
  late Future<List<WorkoutResponse>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.getWorkouts();
  }

  void _refresh() {
    setState(() => _future = widget.api.getWorkouts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<List<WorkoutResponse>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(message: '训练历史加载失败', onRetry: _refresh);
          }
          final workouts = snapshot.data ?? [];
          if (workouts.isEmpty) {
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                _FlatPageHeader(
                  title: '训练历史',
                  subtitle: '每一次记录都会变成长期进步的证据。',
                  trailing: _FlatIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: '刷新',
                    onPressed: _refresh,
                  ),
                ),
                const SizedBox(height: 28),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: _FlatPanel(
                    color: AppColors.surface,
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.history_rounded,
                          color: AppColors.textPrimary,
                          size: 34,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '还没有训练记录',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '完成一次训练后，历史页面会展示训练时长和动作详情。',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return RefreshIndicator(
            color: AppColors.accent,
            backgroundColor: AppColors.surface,
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
              itemCount: workouts.length + 1,
              separatorBuilder: (_, index) =>
                  SizedBox(height: index == 0 ? 24 : 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _FlatPageHeader(
                    title: '训练历史',
                    subtitle: '每一次记录都会变成长期进步的证据。',
                    padding: EdgeInsets.zero,
                    trailing: _FlatIconButton(
                      icon: Icons.refresh_rounded,
                      tooltip: '刷新',
                      onPressed: _refresh,
                    ),
                  );
                }
                final workout = workouts[index - 1];
                return _WorkoutHistoryTile(
                  workout: workout,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkoutDetailPage(
                          workoutId: workout.id,
                          api: widget.api,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _WorkoutHistoryTile extends StatelessWidget {
  const _WorkoutHistoryTile({required this.workout, required this.onTap});

  final WorkoutResponse workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.action,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${workout.workoutDate} · ${workout.durationMinutes ?? 0} 分钟 · 详情查看动作',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({
    super.key,
    required this.workoutId,
    required this.api,
  });

  final int workoutId;
  final FormCarvApi api;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<WorkoutResponse>(
        future: api.getWorkout(workoutId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const EmptyState(title: '训练详情加载失败');
          }
          final workout = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
            children: [
              _FlatPageHeader(
                title: '训练详情',
                subtitle:
                    '${workout.workoutDate} · ${workout.durationMinutes ?? 0} 分钟',
                padding: EdgeInsets.zero,
                leading: _FlatIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: '返回',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: 24),
              _FlatPanel(
                padding: const EdgeInsets.all(22),
                color: AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    if (workout.notes.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(workout.notes),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              for (final exercise in workout.exercises)
                _FlatPanel(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: AppColors.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exerciseName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final set in exercise.sets) SetSummaryRow(set: set),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class DraftExerciseCard extends StatelessWidget {
  const DraftExerciseCard({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onRemove,
  });

  final DraftWorkoutExercise draft;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      color: AppColors.surface,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  draft.exercise.nameZh,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: onRemove,
                color: AppColors.danger,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final set in draft.sets)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        '#${set.setIndex}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: TextFormField(
                      initialValue: _numberText(set.weight),
                      keyboardType: TextInputType.number,
                      decoration: _flatInputDecoration('kg'),
                      onChanged: (value) {
                        set.weight = double.tryParse(value);
                        onChanged();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: TextFormField(
                      initialValue: set.reps.toString(),
                      keyboardType: TextInputType.number,
                      decoration: _flatInputDecoration('次数'),
                      onChanged: (value) {
                        set.reps = int.tryParse(value);
                        onChanged();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: TextFormField(
                      initialValue: _numberText(set.rpe),
                      keyboardType: TextInputType.number,
                      decoration: _flatInputDecoration('RPE'),
                      onChanged: (value) {
                        set.rpe = double.tryParse(value);
                        onChanged();
                      },
                    ),
                  ),
                  _WarmupPill(
                    selected: set.isWarmup,
                    onTap: () {
                      set.isWarmup = !set.isWarmup;
                      onChanged();
                    },
                  ),
                  IconButton(
                    onPressed: draft.sets.length == 1
                        ? null
                        : () {
                            draft.sets.remove(set);
                            draft.renumberSets();
                            onChanged();
                          },
                    color: AppColors.danger,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ],
              ),
            ),
          _FlatActionButton(
            label: '添加一组',
            icon: Icons.add_rounded,
            onPressed: () {
              draft.addSet();
              onChanged();
            },
            backgroundColor: AppColors.accentSoft,
            foregroundColor: AppColors.action,
          ),
        ],
      ),
    );
  }
}

class _WarmupPill extends StatelessWidget {
  const _WarmupPill({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.energy : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(
            '热身',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? AppColors.surface : AppColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class DraftWorkoutExercise {
  DraftWorkoutExercise({required this.exercise, required this.orderIndex})
    : sets = [DraftWorkoutSet(setIndex: 1)];

  final Exercise exercise;
  final int orderIndex;
  final List<DraftWorkoutSet> sets;

  void addSet() {
    sets.add(DraftWorkoutSet(setIndex: sets.length + 1));
  }

  void renumberSets() {
    for (var i = 0; i < sets.length; i++) {
      sets[i].setIndex = i + 1;
    }
  }
}

class DraftWorkoutSet {
  DraftWorkoutSet({
    required this.setIndex,
    this.weight = 0,
    this.reps = 8,
    this.rpe = 8,
    this.isWarmup = false,
  });

  int setIndex;
  double? weight;
  int? reps;
  double? rpe;
  bool isWarmup;
}

class InfoTile extends StatelessWidget {
  const InfoTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(value.isEmpty ? '-' : value),
        ],
      ),
    );
  }
}

class MetaChip extends StatelessWidget {
  const MetaChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label.isEmpty ? '-' : label,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}

class SetSummaryRow extends StatelessWidget {
  const SetSummaryRow({super.key, required this.set});

  final WorkoutSetResponse set;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                '#${set.setIndex}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              '${set.weight ?? 0} kg x ${set.reps ?? 0}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            'RPE ${set.rpe ?? 0}${set.isWarmup ? ' · 热身' : ''}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: message,
      action: SecondaryButton(
        label: '重试',
        icon: Icons.refresh,
        onPressed: onRetry,
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _numberText(num? value) {
  if (value == null) {
    return '';
  }
  if (value % 1 == 0) {
    return value.toInt().toString();
  }
  return value.toString();
}
