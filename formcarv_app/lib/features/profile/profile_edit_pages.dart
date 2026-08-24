part of '../../formcarv.dart';

const _goalOptions = <String, String>{'MUSCLE_GAIN': '增肌', 'FAT_LOSS': '减脂'};
const _genderOptions = <String, String>{
  'MALE': '男',
  'FEMALE': '女',
  'UNSPECIFIED': '不指定',
};
const _experienceOptions = <String, String>{
  'BEGINNER': '新手',
  'INTERMEDIATE': '进阶',
  'ADVANCED': '高级',
};

Future<T?> _showChoiceSheet<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
}) {
  return showCupertinoModalPopup<T>(
    context: context,
    builder: (sheetContext) => CupertinoActionSheet(
      title: Text(title),
      actions: [
        for (final option in options.entries)
          CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(sheetContext, option.key),
            child: Text(
              option.value,
              style: const TextStyle(color: AppColors.textPrimary),
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(sheetContext),
        child: const Text('取消'),
      ),
    ),
  );
}

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({
    super.key,
    required this.api,
    required this.user,
    required this.onSaved,
  });

  final FormCarvApi api;
  final UserResponse user;
  final ValueChanged<UserResponse> onSaved;

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final _displayName = TextEditingController(
    text: widget.user.displayName,
  );
  late final _birthYear = TextEditingController(
    text: widget.user.birthYear?.toString() ?? '',
  );
  late final _height = TextEditingController(
    text: widget.user.heightCm?.toString() ?? '',
  );
  String? _goal;
  String? _gender;
  String? _experience;
  int? _days;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _goal = widget.user.goal;
    _gender = widget.user.gender ?? 'UNSPECIFIED';
    _experience = widget.user.trainingExperience;
    _days = widget.user.weeklyTrainingDays;
  }

  @override
  void dispose() {
    _displayName.dispose();
    _birthYear.dispose();
    _height.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final height = int.tryParse(_height.text);
    final days = _days;
    if (height != null && (height < 100 || height > 250)) {
      setState(() => _error = '身高需在 100–250 cm 之间');
      return;
    }
    if (days != null && (days < 1 || days > 7)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final user = await widget.api.updateProfile(
        displayName: _displayName.text.trim(),
        goal: _goal,
        gender: _gender,
        birthYear: int.tryParse(_birthYear.text),
        heightCm: height,
        trainingExperience: _experience,
        weeklyTrainingDays: days,
      );
      widget.onSaved(user);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = '保存失败，请检查输入');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trainingDays = {for (var day = 1; day <= 7; day++) day: '每周 $day 天'};

    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.paddingOf(context).bottom + 32,
        ),
        children: [
          AppNavigationControls(
            leading: _FlatIconButton(
              icon: LucideIcons.arrowLeft,
              tooltip: '返回',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                const SizedBox(
                  width: 80,
                  height: 80,
                  child: AppImagePlaceholder(circle: true),
                ),
                const SizedBox(height: 12),
                Text(
                  _displayName.text.trim().isEmpty
                      ? widget.user.username
                      : _displayName.text.trim(),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text('基本信息', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Column(
            children: [
              TextField(
                controller: _displayName,
                decoration: _flatInputDecoration('昵称', icon: LucideIcons.user),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _birthYear,
                keyboardType: TextInputType.number,
                decoration: _flatInputDecoration(
                  '出生年份',
                  icon: LucideIcons.calendar,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _height,
                keyboardType: TextInputType.number,
                decoration: _flatInputDecoration(
                  '身高（cm）',
                  icon: LucideIcons.gauge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('训练偏好', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          AppGroupedSection(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
            child: Column(
              children: [
                AppListRow(
                  title: '目标',
                  subtitle: _goalOptions[_goal] ?? '未设置',
                  showDivider: true,
                  onTap: () async {
                    final value = await _showChoiceSheet(
                      context,
                      title: '选择目标',
                      options: _goalOptions,
                    );
                    if (value != null && mounted) setState(() => _goal = value);
                  },
                ),
                AppListRow(
                  title: '性别',
                  subtitle: _genderOptions[_gender] ?? '未设置',
                  showDivider: true,
                  onTap: () async {
                    final value = await _showChoiceSheet(
                      context,
                      title: '选择性别',
                      options: _genderOptions,
                    );
                    if (value != null && mounted) {
                      setState(() => _gender = value);
                    }
                  },
                ),
                AppListRow(
                  title: '训练经验',
                  subtitle: _experienceOptions[_experience] ?? '未设置',
                  showDivider: true,
                  onTap: () async {
                    final value = await _showChoiceSheet(
                      context,
                      title: '选择训练经验',
                      options: _experienceOptions,
                    );
                    if (value != null && mounted) {
                      setState(() => _experience = value);
                    }
                  },
                ),
                AppListRow(
                  title: '训练频率',
                  subtitle: trainingDays[_days] ?? '未设置',
                  onTap: () async {
                    final value = await _showChoiceSheet(
                      context,
                      title: '选择每周训练次数',
                      options: trainingDays,
                    );
                    if (value != null && mounted) setState(() => _days = value);
                  },
                ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 28),
          AppPrimaryButton(
            label: '保存资料',
            loading: _saving,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}

class AccountSecurityPage extends StatefulWidget {
  const AccountSecurityPage({
    super.key,
    required this.api,
    required this.user,
    required this.onSaved,
  });

  final FormCarvApi api;
  final UserResponse user;
  final ValueChanged<UserResponse> onSaved;

  @override
  State<AccountSecurityPage> createState() => _AccountSecurityPageState();
}

class _AccountSecurityPageState extends State<AccountSecurityPage> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _phoneCode = TextEditingController();
  bool _smsEnabled = false;
  bool _working = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    widget.api.smsVerificationEnabled().then((value) {
      if (mounted) setState(() => _smsEnabled = value);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _phone.dispose();
    _phoneCode.dispose();
    super.dispose();
  }

  Future<void> _sendEmailCode() async {
    setState(() => _working = true);
    try {
      await widget.api.requestEmailBindCode(_email.text);
      if (mounted) setState(() => _message = '验证码已发送');
    } catch (_) {
      if (mounted) setState(() => _message = '发送失败，请检查邮箱');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _bindEmail() async {
    setState(() => _working = true);
    try {
      final user = await widget.api.bindEmail(
        email: _email.text,
        code: _code.text,
        currentPassword: _password.text,
      );
      widget.onSaved(user);
      if (mounted) setState(() => _message = '邮箱绑定成功');
    } catch (_) {
      if (mounted) setState(() => _message = '绑定失败，请检查密码和验证码');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _sendPhoneCode() async {
    setState(() => _working = true);
    try {
      await widget.api.requestPhoneBindCode(_phone.text);
      if (mounted) setState(() => _message = '短信验证码已发送');
    } catch (_) {
      if (mounted) setState(() => _message = '手机号无效或短信服务不可用');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _bindPhone() async {
    setState(() => _working = true);
    try {
      final user = await widget.api.bindPhone(
        mainlandNumber: _phone.text,
        code: _phoneCode.text,
        currentPassword: _password.text,
      );
      widget.onSaved(user);
      if (mounted) setState(() => _message = '手机号绑定成功');
    } catch (_) {
      if (mounted) setState(() => _message = '绑定失败，请检查密码和验证码');
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          MediaQuery.paddingOf(context).bottom + 32,
        ),
        children: [
          AppNavigationControls(
            leading: _FlatIconButton(
              icon: LucideIcons.arrowLeft,
              tooltip: '返回',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceMuted,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    LucideIcons.shieldCheck,
                    color: AppColors.iconPrimary,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 12),
                Text('登录与验证', style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Text('身份确认', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _password,
            obscureText: true,
            textInputAction: TextInputAction.done,
            decoration: _flatInputDecoration('当前密码', icon: LucideIcons.lock),
          ),
          const SizedBox(height: 28),
          Text('邮箱', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.user.emailVerified
                    ? '已验证：${widget.user.email}'
                    : '尚未绑定，绑定后可用于找回密码',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: _flatInputDecoration('邮箱', icon: LucideIcons.mail),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _code,
                keyboardType: TextInputType.number,
                decoration: _flatInputDecoration(
                  '验证码',
                  icon: LucideIcons.badgeCheck,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: _working ? null : _sendEmailCode,
                child: const Text('发送验证码'),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _working ? null : _bindEmail,
                child: const Text('确认邮箱'),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('手机号', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (_smsEnabled)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: _flatInputDecoration(
                    '手机号',
                    icon: LucideIcons.smartphone,
                  ).copyWith(prefixText: '+86 '),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _phoneCode,
                  keyboardType: TextInputType.number,
                  decoration: _flatInputDecoration(
                    '短信验证码',
                    icon: LucideIcons.badgeCheck,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: _working ? null : _sendPhoneCode,
                  child: const Text('发送验证码'),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: _working ? null : _bindPhone,
                  child: const Text('确认手机号'),
                ),
              ],
            )
          else
            Row(
              children: [
                const Icon(
                  LucideIcons.smartphone,
                  color: AppColors.iconSecondary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '短信验证暂未开放',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
          if (_message != null) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surfaceTint,
                borderRadius: BorderRadius.circular(AppRadius.input),
              ),
              child: Text(
                _message!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
