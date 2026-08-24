part of '../../formcarv.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.api,
    this.user,
    this.onUserChanged,
    required this.onLogout,
    this.initialIndex = 0,
  });

  final FormCarvApi api;
  final UserResponse? user;
  final ValueChanged<UserResponse>? onUserChanged;
  final Future<void> Function() onLogout;
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex < 0
        ? 0
        : widget.initialIndex > 3
        ? 3
        : widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        api: widget.api,
        onStartWorkout: () => setState(() => _index = 1),
        onOpenNutrition: () => setState(() => _index = 2),
        onOpenProfile: () => setState(() => _index = 3),
      ),
      TrainingHubPage(api: widget.api),
      const NutritionPage(),
      ProfilePage(
        api: widget.api,
        user: widget.user,
        onUserChanged: widget.onUserChanged,
        onLogout: widget.onLogout,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: _FloatingCapsuleNavBar(
        selectedIndex: _index,
        onSelected: (value) => setState(() => _index = value),
      ),
    );
  }
}

class _FloatingCapsuleNavBar extends StatelessWidget {
  const _FloatingCapsuleNavBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _items = [
    _NavItem(LucideIcons.home, LucideIcons.home, '首页'),
    _NavItem(LucideIcons.zap, LucideIcons.zap, '训练'),
    _NavItem(LucideIcons.pieChart, LucideIcons.pieChart, '饮食'),
    _NavItem(LucideIcons.user, LucideIcons.user, '我的'),
  ];

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.button);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.78),
                  borderRadius: radius,
                  border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.7),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < _items.length; i++)
                        Expanded(
                          child: _FlatNavButton(
                            item: _items[i],
                            selected: selectedIndex == i,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              onSelected(i);
                            },
                          ),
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
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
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
    final color = selected ? AppColors.iconPrimary : AppColors.iconDisabled;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.textPrimary.withValues(alpha: 0.06)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? item.selectedIcon : item.icon,
                color: color,
                size: 23,
              ),
              const SizedBox(height: 5),
              Text(
                item.label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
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
        borderRadius: BorderRadius.circular(AppRadius.panel),
        border: color == AppColors.surface
            ? Border.all(color: AppColors.border)
            : null,
      ),
      child: child,
    );
  }
}

class _FlatActionButton extends StatelessWidget {
  const _FlatActionButton({
    required this.label,
    this.icon,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.buttonBackground,
      borderRadius: BorderRadius.circular(AppRadius.button),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.button),
        onTap: loading ? null : onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 54),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (loading)
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.buttonForeground,
                    ),
                  )
                else if (icon != null)
                  Icon(icon, size: 19, color: AppColors.buttonForeground),
                if (loading || icon != null) const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      loading ? '保存中...' : label,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.buttonForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
        fixedSize: const Size(46, 46),
        shape: const CircleBorder(),
      ),
    );
  }
}

InputDecoration _flatInputDecoration(String label, {IconData? icon}) {
  return InputDecoration(
    hintText: label,
    prefixIcon: icon == null ? null : Icon(icon, color: Colors.black, size: 20),
  );
}

InputDecoration _darkInputDecoration(String label, {IconData? icon}) {
  return _flatInputDecoration(label, icon: icon);
}
