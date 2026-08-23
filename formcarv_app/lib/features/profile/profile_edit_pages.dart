part of '../../formcarv.dart';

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
    return Scaffold(
      appBar: AppBar(title: const Text('个人资料')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _displayName,
            decoration: _flatInputDecoration('昵称'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _goal,
            decoration: _flatInputDecoration('目标'),
            items: const [
              DropdownMenuItem(value: 'MUSCLE_GAIN', child: Text('增肌')),
              DropdownMenuItem(value: 'FAT_LOSS', child: Text('减脂')),
            ],
            onChanged: (value) => setState(() => _goal = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _gender,
            decoration: _flatInputDecoration('性别'),
            items: const [
              DropdownMenuItem(value: 'MALE', child: Text('男')),
              DropdownMenuItem(value: 'FEMALE', child: Text('女')),
              DropdownMenuItem(value: 'UNSPECIFIED', child: Text('不指定')),
            ],
            onChanged: (value) => setState(() => _gender = value),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _birthYear,
            keyboardType: TextInputType.number,
            decoration: _flatInputDecoration('出生年份'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _height,
            keyboardType: TextInputType.number,
            decoration: _flatInputDecoration('身高（cm）'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _experience,
            decoration: _flatInputDecoration('训练经验'),
            items: const [
              DropdownMenuItem(value: 'BEGINNER', child: Text('新手')),
              DropdownMenuItem(value: 'INTERMEDIATE', child: Text('进阶')),
              DropdownMenuItem(value: 'ADVANCED', child: Text('高级')),
            ],
            onChanged: (value) => setState(() => _experience = value),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _days,
            decoration: _flatInputDecoration('每周训练次数'),
            items: [
              for (var day = 1; day <= 7; day++)
                DropdownMenuItem(value: day, child: Text('每周 $day 天')),
            ],
            onChanged: (value) => setState(() => _days = value),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 20),
          _FlatActionButton(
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
      appBar: AppBar(title: const Text('账户安全')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.user.emailVerified
                ? '已验证邮箱：${widget.user.email}'
                : '尚未绑定邮箱，绑定后可找回密码',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: _flatInputDecoration('邮箱'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: _working ? null : _sendEmailCode,
            child: const Text('发送邮箱验证码'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            decoration: _flatInputDecoration('验证码'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _password,
            obscureText: true,
            decoration: _flatInputDecoration('当前密码'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _working ? null : _bindEmail,
            child: const Text('绑定或更换邮箱'),
          ),
          const Divider(height: 40),
          Text(
            _smsEnabled ? '手机号绑定（中国大陆 +86）' : '手机号绑定暂未开放',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (_smsEnabled) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: _flatInputDecoration(
                '手机号',
              ).copyWith(prefixText: '+86 '),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _working ? null : _sendPhoneCode,
              child: const Text('发送短信验证码'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _phoneCode,
              keyboardType: TextInputType.number,
              decoration: _flatInputDecoration('短信验证码'),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: _working ? null : _bindPhone,
              child: const Text('绑定或更换手机号'),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 14),
            Text(_message!),
          ],
        ],
      ),
    );
  }
}
