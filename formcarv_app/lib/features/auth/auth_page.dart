part of '../../formcarv.dart';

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
                              _AuthFormHeader(onBack: _backToEntry),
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

class _AuthBackdrop extends StatelessWidget {
  const _AuthBackdrop();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.background,
      child: SizedBox.expand(),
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
    return SizedBox(
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: emphasis ? AppColors.action : AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.button),
            onTap: onPressed,
            child: Center(child: child),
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
    final foreground = emphasis ? AppColors.surface : AppColors.textPrimary;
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
                color: AppColors.surface,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(icon, size: 19, color: AppColors.surface),
              ],
            ),
    );
  }
}

class _AuthFormHeader extends StatelessWidget {
  const _AuthFormHeader({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return AppNavigationControls(
      leading: _FlatIconButton(
        icon: Icons.arrow_back_rounded,
        tooltip: '返回',
        onPressed: onBack,
      ),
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
        fillColor: AppColors.surface,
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
