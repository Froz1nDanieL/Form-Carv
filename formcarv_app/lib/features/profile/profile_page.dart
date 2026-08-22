part of '../../formcarv.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.onLogout});

  final Future<void> Function() onLogout;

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
                options: MeshGradientOptions(blend: 3, noiseIntensity: 0.06),
                child: SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _ProfileTopActions(),
                            const SizedBox(height: 24),
                            const _ProfileIdentity(),
                            const SizedBox(height: 28),
                            const _ProfileGoalCard(),
                            const SizedBox(height: 16),
                            const _ProfileQuickActions(),
                            const SizedBox(height: 32),
                            Text(
                              '账户与数据',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            const _ProfileSettingsList(),
                            const SizedBox(height: 22),
                            _FlatActionButton(
                              label: '退出登录',
                              onPressed: onLogout,
                              backgroundColor: const Color(0xFFFDEDEC),
                              foregroundColor: AppColors.danger,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProfileTopActions extends StatelessWidget {
  const _ProfileTopActions();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Flexible(child: _ProfilePlanBadge()),
        const Spacer(),
        _ProfileRoundIconButton(
          tooltip: '通知',
          icon: CupertinoIcons.bell,
          onPressed: () {},
        ),
        const SizedBox(width: 4),
        _ProfileRoundIconButton(
          tooltip: '设置',
          icon: CupertinoIcons.gear_alt,
          onPressed: () {},
        ),
      ],
    );
  }
}

class _ProfilePlanBadge extends StatelessWidget {
  const _ProfilePlanBadge();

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
          const Icon(
            CupertinoIcons.bolt_horizontal_circle,
            color: AppColors.iconPrimary,
            size: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '增肌计划',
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
        foregroundColor: AppColors.textPrimary,
        shape: const CircleBorder(),
      ),
      icon: Icon(icon, size: 24),
    );
  }
}

class _ProfileIdentity extends StatelessWidget {
  const _ProfileIdentity();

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
          '肌刻用户',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontSize: 28,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        TextButton(
          onPressed: () {},
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('管理个人资料'),
              SizedBox(width: 3),
              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: AppColors.iconPrimary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileGoalCard extends StatelessWidget {
  const _ProfileGoalCard();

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
                  '增肌进阶',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text('计划进行中', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileQuickActions extends StatelessWidget {
  const _ProfileQuickActions();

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
              icon: CupertinoIcons.calendar,
              title: '训练频率',
            ),
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-nutrition'),
              width: cardWidth,
              height: cardHeight,
              icon: CupertinoIcons.heart,
              title: '饮食偏好',
            ),
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-body'),
              width: cardWidth,
              height: cardHeight,
              icon: CupertinoIcons.gauge,
              title: '身体数据',
            ),
            _ProfileQuickCard(
              key: const ValueKey('profile-quick-summary'),
              width: cardWidth,
              height: cardHeight,
              icon: CupertinoIcons.chart_bar,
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
  });

  final double width;
  final double height;
  final IconData icon;
  final String title;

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
        ],
      ),
    );
  }
}

class _ProfileSettingsList extends StatelessWidget {
  const _ProfileSettingsList();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _ProfileSettingTile(
          icon: CupertinoIcons.person_crop_circle,
          title: '个人资料',
          showDivider: true,
        ),
        _ProfileSettingTile(
          icon: CupertinoIcons.arrow_2_circlepath,
          title: '数据同步',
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
  });

  final IconData icon;
  final String title;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return AppListRow(
      title: title,
      showDivider: showDivider,
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: AppColors.iconPrimary, size: 21),
      ),
    );
  }
}
