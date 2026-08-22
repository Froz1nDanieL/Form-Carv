part of '../../formcarv.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.api,
    required this.onStartWorkout,
    required this.onOpenNutrition,
    required this.onOpenProfile,
  });

  final FormCarvApi api;
  final VoidCallback onStartWorkout;
  final VoidCallback onOpenNutrition;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return AppScreen(
      children: [
        const _HomeTopBar(),
        const SizedBox(height: 28),
        Text('早上好，今天也要认真对待自己。', style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 18),
        _TrainingHeroCard(onStartWorkout: onStartWorkout),
        const SizedBox(height: 24),
        const _WeeklyTrainingSection(),
        const SizedBox(height: 24),
        _NutritionSnapshot(onTap: onOpenNutrition),
      ],
    );
  }
}

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'FormCarv',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: ' 肌刻',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: '通知',
          onPressed: () {},
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          icon: const Icon(CupertinoIcons.bell, size: 25),
        ),
      ],
    );
  }
}

class _TrainingHeroCard extends StatelessWidget {
  const _TrainingHeroCard({required this.onStartWorkout});

  final VoidCallback onStartWorkout;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 340;
        return Material(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.panel),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onStartWorkout,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 260),
              child: Stack(
                children: [
                  Positioned(
                    right: compact ? -18 : 0,
                    bottom: 18,
                    child: IgnorePointer(
                      child: AppImagePlaceholder(
                        width: compact ? 118 : 146,
                        height: compact ? 112 : 134,
                        borderRadius: AppRadius.control,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '今日训练',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: compact ? 148 : 174,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '胸部 + 三头',
                              maxLines: 1,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontSize: compact ? 28 : 30),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          '预计 60 分钟',
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: compact ? 145 : 152,
                          child: FilledButton(
                            onPressed: onStartWorkout,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '开始训练',
                                      maxLines: 1,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(color: AppColors.surface),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  CupertinoIcons.arrow_right,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WeeklyTrainingSection extends StatelessWidget {
  const _WeeklyTrainingSection();

  @override
  Widget build(BuildContext context) {
    const days = [
      ('一', 17, true, false),
      ('二', 18, true, false),
      ('三', 19, true, false),
      ('四', 20, true, true),
      ('五', 21, false, false),
      ('六', 22, false, false),
      ('日', 23, false, false),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '本周训练',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            text: '4',
            children: [
              TextSpan(
                text: ' / 6 次',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontSize: 30, height: 1.05),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final day in days)
              Expanded(
                child: _TrainingCalendarDay(
                  weekday: day.$1,
                  date: day.$2,
                  completed: day.$3,
                  today: day.$4,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TrainingCalendarDay extends StatelessWidget {
  const _TrainingCalendarDay({
    required this.weekday,
    required this.date,
    required this.completed,
    required this.today,
  });

  final String weekday;
  final int date;
  final bool completed;
  final bool today;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final expanded = textScale > 1.3;
    final todayLabelHeight = expanded ? 24.0 : 12.0;
    final weekdayHeight = expanded ? 30.0 : 15.0;
    final dateSize = expanded ? 42.0 : 34.0;
    final labelGap = expanded ? 4.0 : 1.0;
    final dateGap = expanded ? 7.0 : 4.0;
    final dotSize = expanded ? 7.0 : 6.0;

    return Column(
      children: [
        SizedBox(
          height: todayLabelHeight,
          child: today
              ? Text(
                  '今天',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontSize: expanded ? 11 : 10,
                    fontWeight: FontWeight.w600,
                  ),
                )
              : null,
        ),
        SizedBox(height: labelGap),
        SizedBox(
          height: weekdayHeight,
          child: Text(
            weekday,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: AppColors.textPrimary),
          ),
        ),
        SizedBox(height: labelGap),
        SizedBox(
          key: ValueKey('home-week-date-$date'),
          width: dateSize,
          height: dateSize,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: today ? AppColors.accentSoft : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$date',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: today ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: dateGap),
        Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: completed ? AppColors.accent : AppColors.textTertiary,
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

class _NutritionSnapshot extends StatelessWidget {
  const _NutritionSnapshot({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppGroupedSection(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: AppListRow(title: '今日营养', value: '1538 千卡', onTap: onTap),
    );
  }
}
