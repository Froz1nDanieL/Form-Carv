part of '../../formcarv.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.onLogout,
    this.api,
    this.user,
    this.onUserChanged,
  });

  final Future<void> Function() onLogout;
  final FormCarvApi? api;
  final UserResponse? user;
  final ValueChanged<UserResponse>? onUserChanged;

  UserResponse get _visibleUser =>
      user ??
      const UserResponse(
        id: 0,
        username: '',
        displayName: '肌刻用户',
        goal: 'MUSCLE_GAIN',
      );

  void _openProfileEditor(BuildContext context) {
    if (api == null || onUserChanged == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileEditPage(
          api: api!,
          user: _visibleUser,
          onSaved: onUserChanged!,
        ),
      ),
    );
  }

  void _openSecurity(BuildContext context) {
    if (api == null || onUserChanged == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AccountSecurityPage(
          api: api!,
          user: _visibleUser,
          onSaved: onUserChanged!,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LayoutBuilder(
        builder: (context, viewport) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: viewport.maxHeight),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: viewport.maxHeight * 0.46,
                    child: MeshGradient(
                      key: const ValueKey('profile-mesh-gradient-background'),
                      points: [
                        MeshGradientPoint(
                          position: const Offset(0.02, 0.02),
                          color: AppColors.profileGradientAccent,
                        ),
                        MeshGradientPoint(
                          position: const Offset(0.5, 0.06),
                          color: AppColors.profileMeshBlue,
                        ),
                        MeshGradientPoint(
                          position: const Offset(0.98, 0.02),
                          color: AppColors.profileGradientPrimary,
                        ),
                        MeshGradientPoint(
                          position: const Offset(0.12, 0.42),
                          color: AppColors.profileMeshMint,
                        ),
                        MeshGradientPoint(
                          position: const Offset(0.9, 0.44),
                          color: AppColors.profileGradientFade,
                        ),
                        MeshGradientPoint(
                          position: const Offset(0.5, 1),
                          color: AppColors.surface,
                        ),
                      ],
                      options: MeshGradientOptions(
                        blend: 3,
                        noiseIntensity: 0.06,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: viewport.maxHeight * 0.46,
                    child: const DecoratedBox(
                      key: ValueKey('profile-gradient-fade'),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x00FFFFFF),
                            Color(0x00FFFFFF),
                            AppColors.surface,
                          ],
                          stops: [0, 0.58, 1],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    bottom: false,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            20,
                            14,
                            20,
                            MediaQuery.paddingOf(context).bottom + 36,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _ProfileTopActions(user: _visibleUser),
                              const SizedBox(height: 24),
                              _ProfileIdentity(
                                user: _visibleUser,
                                onManage: api == null
                                    ? null
                                    : () => _openProfileEditor(context),
                              ),
                              const SizedBox(height: 28),
                              _ProfileGoalCard(user: _visibleUser),
                              const SizedBox(height: 16),
                              _ProfileQuickActions(user: _visibleUser),
                              const SizedBox(height: 32),
                              Text(
                                '账户与数据',
                                style: Theme.of(context).textTheme.titleLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              _ProfileSettingsList(
                                onProfile: api == null
                                    ? null
                                    : () => _openProfileEditor(context),
                                onSecurity: api == null
                                    ? null
                                    : () => _openSecurity(context),
                              ),
                              const SizedBox(height: 22),
                              _FlatActionButton(
                                label: '退出登录',
                                onPressed: onLogout,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileTopActions extends StatelessWidget {
  const _ProfileTopActions({required this.user});

  final UserResponse user;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Flexible(child: _ProfilePlanBadge(goal: user.goal)),
        const Spacer(),
        _ProfileRoundIconButton(
          tooltip: '通知',
          icon: LucideIcons.bell,
          onPressed: () {},
        ),
        const SizedBox(width: 4),
        _ProfileRoundIconButton(
          tooltip: '设置',
          icon: LucideIcons.settings,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _ProfilePlanBadge extends StatelessWidget {
  const _ProfilePlanBadge({this.goal});

  final String? goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 44, maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.zap, color: AppColors.iconPrimary, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                goal == 'FAT_LOSS' ? '减脂计划' : '增肌计划',
                maxLines: 1,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileRoundIconButton extends StatelessWidget {
  const _ProfileRoundIconButton({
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
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      style: IconButton.styleFrom(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.iconOnDark,
        shape: const CircleBorder(),
      ),
      icon: Icon(icon, size: 24),
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity({required this.user, this.onManage});

  final UserResponse user;
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          padding: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
          ),
          child: const AppImagePlaceholder(circle: true),
        ),
        const SizedBox(height: 12),
        Text(
          user.displayName.isEmpty ? user.username : user.displayName,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: AppColors.iconOnDark,
          ),
        ),
        const SizedBox(height: 5),
        TextButton(
          onPressed: onManage,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.iconOnDark,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('管理个人资料'),
              SizedBox(width: 3),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: AppColors.iconOnDark,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileGoalCard extends StatelessWidget {
  const _ProfileGoalCard({required this.user});

  final UserResponse user;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('profile-goal-card'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('当前目标', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 5),
                Text(
                  user.goal == 'FAT_LOSS'
                      ? '减脂塑形'
                      : user.goal == 'MUSCLE_GAIN'
                      ? '增肌进阶'
                      : '尚未设置',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  user.profileCompleted ? '档案已完善' : '完善档案以生成计划',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileQuickActions extends StatelessWidget {
  const _ProfileQuickActions({required this.user});

  final UserResponse user;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final cardHeight = textScale > 1.6
        ? 196.0
        : textScale > 1.3
        ? 154.0
        : 116.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-training'),
              width: cardWidth,
              height: cardHeight,
              icon: LucideIcons.calendar,
              title: '训练频率',
              value: user.weeklyTrainingDays == null
                  ? null
                  : '每周 ${user.weeklyTrainingDays} 天',
            ),
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-nutrition'),
              width: cardWidth,
              height: cardHeight,
              icon: LucideIcons.heart,
              title: '饮食偏好',
            ),
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-body'),
              width: cardWidth,
              height: cardHeight,
              icon: LucideIcons.gauge,
              title: '身体数据',
            ),
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-summary'),
              width: cardWidth,
              height: cardHeight,
              icon: LucideIcons.barChart,
              title: '周总结',
            ),
          ],
        );
      },
    );
  }
}

class _ProfileQuickCard extends StatelessWidget {
  const _ProfileQuickCard({
    super.key,
    required this.width,
    required this.height,
    required this.icon,
    required this.title,
    this.value,
  });

  final double width;
  final double height;
  final IconData icon;
  final String title;
  final String? value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.iconPrimary, size: 24),
          const Spacer(),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (value != null) ...[
            const SizedBox(height: 3),
            Text(value!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _ProfileSettingsList extends StatelessWidget {
  const _ProfileSettingsList({this.onProfile, this.onSecurity});

  final VoidCallback? onProfile;
  final VoidCallback? onSecurity;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ProfileSettingTile(
          icon: LucideIcons.userCircle,
          title: '个人资料',
          showDivider: true,
          onTap: onProfile,
        ),
        _ProfileSettingTile(
          icon: LucideIcons.shieldCheck,
          title: '账户安全',
          onTap: onSecurity,
        ),
      ],
    );
  }
}

class _ProfileSettingTile extends StatelessWidget {
  const _ProfileSettingTile({
    required this.icon,
    required this.title,
    this.showDivider = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final bool showDivider;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppListRow(
      title: title,
      onTap: onTap,
      showDivider: showDivider,
      leading: Icon(icon, color: AppColors.iconPrimary, size: 24),
    );
  }
}
