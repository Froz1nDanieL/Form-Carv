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
  final _emailController = TextEditingController();
  final _emailCodeController = TextEditingController();
  _AuthView? _activeView;
  bool _submitting = false;
  bool _sendingCode = false;
  String? _error;

  bool get _registerMode => _activeView == _AuthView.register;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    _emailController.dispose();
    _emailCodeController.dispose();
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
              email: _emailController.text.trim(),
              emailCode: _emailCodeController.text.trim(),
              displayName: _displayNameController.text,
            )
          : await widget.api.login(
              identifier: _usernameController.text.trim(),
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

  Future<void> _sendRegistrationCode() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() => _error = '请先输入有效邮箱');
      return;
    }
    setState(() {
      _sendingCode = true;
      _error = null;
    });
    try {
      await widget.api.requestRegistrationEmailCode(email);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('验证码已发送，有效期 10 分钟')));
      }
    } catch (_) {
      if (mounted) setState(() => _error = '验证码发送失败，请稍后重试');
    } finally {
      if (mounted) setState(() => _sendingCode = false);
    }
  }

  Future<void> _openPasswordReset() async {
    final identifier = TextEditingController(text: _usernameController.text);
    final code = TextEditingController();
    final password = TextEditingController();
    var sending = false;
    var resetting = false;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('找回密码'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: identifier,
                  decoration: _flatInputDecoration('用户名或邮箱'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: code,
                  keyboardType: TextInputType.number,
                  decoration: _flatInputDecoration('6 位验证码'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: _flatInputDecoration('新密码（8–72 位）'),
                ),
                if (error != null) ...[
                  const SizedBox(height: 10),
                  Text(error!, style: const TextStyle(color: AppColors.danger)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: sending
                  ? null
                  : () async {
                      setDialogState(() {
                        sending = true;
                        error = null;
                      });
                      try {
                        await widget.api.requestPasswordResetCode(
                          identifier: identifier.text,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('如账号存在，验证码已发送')),
                          );
                        }
                      } catch (_) {
                        setDialogState(() => error = '发送失败，请稍后重试');
                      } finally {
                        setDialogState(() => sending = false);
                      }
                    },
              child: Text(sending ? '发送中…' : '发送验证码'),
            ),
            FilledButton(
              onPressed: resetting
                  ? null
                  : () async {
                      if (code.text.length != 6 ||
                          password.text.length < 8 ||
                          password.text.length > 72) {
                        setDialogState(() => error = '请检查验证码和新密码');
                        return;
                      }
                      setDialogState(() {
                        resetting = true;
                        error = null;
                      });
                      try {
                        await widget.api.resetPassword(
                          identifier: identifier.text,
                          code: code.text,
                          newPassword: password.text,
                        );
                        if (context.mounted) Navigator.pop(context);
                      } catch (_) {
                        setDialogState(() => error = '验证码无效或已过期');
                      } finally {
                        if (context.mounted) {
                          setDialogState(() => resetting = false);
                        }
                      }
                    },
              child: Text(resetting ? '重置中…' : '重置密码'),
            ),
          ],
        ),
      ),
    );
    identifier.dispose();
    code.dispose();
    password.dispose();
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
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 414,
                                      ),
                                      child: AutofillGroup(
                                        child: _AuthPanel(
                                          compact: compact,
                                          formKey: _formKey,
                                          usernameController:
                                              _usernameController,
                                          passwordController:
                                              _passwordController,
                                          displayNameController:
                                              _displayNameController,
                                          emailController: _emailController,
                                          emailCodeController:
                                              _emailCodeController,
                                          registerMode: _registerMode,
                                          submitting: _submitting,
                                          sendingCode: _sendingCode,
                                          error: _error,
                                          onSendCode: _sendRegistrationCode,
                                          onForgotPassword: _openPasswordReset,
                                          onSubmit: _submit,
                                        ),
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
    required this.emailController,
    required this.emailCodeController,
    required this.registerMode,
    required this.submitting,
    required this.sendingCode,
    required this.error,
    required this.onSubmit,
    required this.onSendCode,
    required this.onForgotPassword,
  });

  final bool compact;
  final GlobalKey<FormState> formKey;
  final TextEditingController usernameController;
  final TextEditingController passwordController;
  final TextEditingController displayNameController;
  final TextEditingController emailController;
  final TextEditingController emailCodeController;
  final bool registerMode;
  final bool submitting;
  final bool sendingCode;
  final String? error;
  final VoidCallback onSubmit;
  final VoidCallback onSendCode;
  final VoidCallback onForgotPassword;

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
              label: registerMode ? '用户名' : '用户名或邮箱',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '不能为空';
                }
                if (registerMode &&
                    !RegExp(r'^[a-z0-9_]{3,32}$').hasMatch(value.trim())) {
                  return '使用 3–32 位小写字母、数字或下划线';
                }
                return null;
              },
            ),
            if (registerMode) ...[
              const SizedBox(height: 12),
              _AuthTextField(
                controller: emailController,
                label: '邮箱',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                validator: (value) =>
                    value != null &&
                        RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(value.trim())
                    ? null
                    : '请输入有效邮箱',
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _AuthTextField(
                      controller: emailCodeController,
                      label: '邮箱验证码',
                      icon: Icons.verified_outlined,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      validator: (value) =>
                          RegExp(r'^\d{6}$').hasMatch(value ?? '')
                          ? null
                          : '请输入 6 位验证码',
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: sendingCode ? null : onSendCode,
                    child: Text(sendingCode ? '发送中…' : '发送验证码'),
                  ),
                ],
              ),
            ],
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
                if (value == null || value.isEmpty) {
                  return '密码不能为空';
                }
                if (registerMode && (value.length < 8 || value.length > 72)) {
                  return '请输入 8–72 个字符';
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
            if (!registerMode)
              TextButton(
                onPressed: onForgotPassword,
                child: const Text('忘记密码？'),
              ),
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
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      onFieldSubmitted: onFieldSubmitted,
      keyboardType: keyboardType,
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
