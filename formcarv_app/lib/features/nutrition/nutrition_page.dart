part of '../../formcarv.dart';

class NutritionPage extends StatelessWidget {
  const NutritionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 34),
          children: [
            _FlatPanel(
              color: AppColors.surface,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 104,
                        height: 104,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 96,
                              height: 96,
                              child: CircularProgressIndicator(
                                value: .73,
                                strokeWidth: 9,
                                strokeCap: StrokeCap.round,
                                backgroundColor: AppColors.border,
                                color: AppColors.accent,
                              ),
                            ),
                            SizedBox(
                              width: 72,
                              height: 72,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '还可以吃',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                    Text(
                                      '562',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: AppColors.textPrimary,
                                            fontSize: 32,
                                            height: 1,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      '千卡',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelMedium
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '已摄入',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text.rich(
                                TextSpan(
                                  text: '1538',
                                  children: [
                                    TextSpan(
                                      text: ' / 2100 千卡',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: AppColors.textSecondary,
                                            fontWeight: FontWeight.w400,
                                          ),
                                    ),
                                  ],
                                ),
                                maxLines: 1,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            const _FlatPanel(
              color: AppColors.surface,
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              child: Column(
                children: [
                  _MacroProgress(label: '蛋白质', value: '118 g'),
                  SizedBox(height: 22),
                  _MacroProgress(label: '碳水', value: '165 g'),
                  SizedBox(height: 22),
                  _MacroProgress(label: '脂肪', value: '45 g'),
                  SizedBox(height: 22),
                  _MacroProgress(label: '膳食纤维', value: '18 g'),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text('餐次记录', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const _MealRecordCard(title: '早餐', time: '07:30', kcal: '542'),
            const SizedBox(height: 14),
            const _MealRecordCard(title: '午餐', time: '12:30', kcal: '598'),
            const SizedBox(height: 14),
            const _MealRecordCard(title: '加餐', time: '16:30', kcal: '198'),
            const SizedBox(height: 24),
            const _NutritionAdviceCard(),
          ],
        ),
      ),
    );
  }
}

class _MacroProgress extends StatelessWidget {
  const _MacroProgress({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final progress = switch (label) {
      '蛋白质' => 118 / 160,
      '碳水' => 165 / 220,
      '脂肪' => 45 / 60,
      _ => 18 / 25,
    };
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.chip),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.border,
              color: AppColors.accent,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _MealRecordCard extends StatelessWidget {
  const _MealRecordCard({
    required this.title,
    required this.time,
    required this.kcal,
  });

  final String title;
  final String time;
  final String kcal;

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      color: AppColors.surface,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const AppImagePlaceholder(width: 78, height: 78, borderRadius: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$kcal 千卡',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _NutritionAdviceCard extends StatelessWidget {
  const _NutritionAdviceCard();

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      color: AppColors.accentSoft,
      padding: const EdgeInsets.all(22),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              CupertinoIcons.bolt_fill,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '训练后饮食建议',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '训练后 30-60 分钟内补充蛋白质和碳水，有助于恢复和生长。',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
