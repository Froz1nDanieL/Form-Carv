part of '../../formcarv.dart';

class TrainingHubPage extends StatefulWidget {
  const TrainingHubPage({super.key, required this.api});

  final FormCarvApi api;

  @override
  State<TrainingHubPage> createState() => _TrainingHubPageState();
}

class _TrainingHubSnapshot {
  const _TrainingHubSnapshot({this.workouts, this.weeklySets = 0});

  /// null 表示加载失败，页面上退回静态文案。
  final List<WorkoutResponse>? workouts;
  final double weeklySets;
}

class _TrainingHubPageState extends State<TrainingHubPage> {
  DateTime _date = DateTime.now();
  late final Future<_TrainingHubSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadSnapshot();
  }

  Future<_TrainingHubSnapshot> _loadSnapshot() async {
    final results = await Future.wait([
      widget.api.getWorkouts().then<List<WorkoutResponse>?>(
        (value) => value,
        onError: (_) => null,
      ),
      widget.api.getExercises().then<List<Exercise>?>(
        (value) => value,
        onError: (_) => null,
      ),
    ]);
    final workouts = results[0] as List<WorkoutResponse>?;
    final exercises = results[1] as List<Exercise>?;
    var weeklySets = 0.0;
    if (workouts != null && exercises != null) {
      weeklySets = analyzeMuscleVolume(
        workouts: workouts,
        exercises: exercises,
        range: MuscleAnalysisRange.last7Days(DateTime.now()),
      ).totalWeightedSets;
    }
    return _TrainingHubSnapshot(workouts: workouts, weeklySets: weeklySets);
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

  void _startWorkout() {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (_) => WorkoutStartPage(api: widget.api)),
    );
  }

  void _openLibrary() {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (_) => ExerciseListPage(api: widget.api)),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => WorkoutHistoryPage(api: widget.api),
      ),
    );
  }

  void _openAnalysis() {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => MuscleAnalysisPage(api: widget.api),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(
            22,
            18,
            22,
            MediaQuery.paddingOf(context).bottom + 34,
          ),
          children: [
            _TrainingPlanCard(
              date: _date,
              onPickDate: _pickDate,
              onStart: _startWorkout,
            ),
            const SizedBox(height: 16),
            FutureBuilder<_TrainingHubSnapshot>(
              future: _future,
              builder: (context, snapshot) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _HubEntryRow(
                      historyValue: _historyValue(snapshot),
                      onOpenLibrary: _openLibrary,
                      onOpenHistory: _openHistory,
                    ),
                    const SizedBox(height: 12),
                    _HubAnalysisCard(
                      valueText: _analysisValue(snapshot),
                      onTap: _openAnalysis,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String _historyValue(AsyncSnapshot<_TrainingHubSnapshot> snapshot) {
    final workouts = snapshot.data?.workouts;
    if (snapshot.connectionState != ConnectionState.done || workouts == null) {
      return '回顾每一次训练';
    }
    if (workouts.isEmpty) {
      return '还没有训练记录';
    }
    return '${workouts.length} 次训练';
  }

  String _analysisValue(AsyncSnapshot<_TrainingHubSnapshot> snapshot) {
    final data = snapshot.data;
    if (snapshot.connectionState != ConnectionState.done ||
        data?.workouts == null) {
      return '查看各肌群训练量';
    }
    if (data!.weeklySets <= 0) {
      return '近7天还没有有效组';
    }
    return '近7天 ${data.weeklySets.toStringAsFixed(1)} 有效组';
  }
}

/// 记录：今日计划 + 开始训练的整幅主卡。
class _TrainingPlanCard extends StatelessWidget {
  const _TrainingPlanCard({
    required this.date,
    required this.onPickDate,
    required this.onStart,
  });

  final DateTime date;
  final VoidCallback onPickDate;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    const days = ['一', '二', '三', '四', '五', '六', '日'];
    return _FlatPanel(
      color: AppColors.surface,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '增肌进阶',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              _MiniOutlineButton(
                label: _formatDate(date),
                icon: LucideIcons.calendarDays,
                onTap: onPickDate,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < days.length; i++)
                _WeekDot(label: days[i], active: i < 5, current: i == 2),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(color: AppColors.border, height: 1, thickness: 1),
          const SizedBox(height: 20),
          Text('今日训练', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 10),
          Text(
            '胸部 + 三头',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '预计 60 分钟',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: _FlatActionButton(
              label: '开始训练',
              icon: LucideIcons.arrowRight,
              onPressed: onStart,
            ),
          ),
        ],
      ),
    );
  }
}

/// 动作库 + 历史：两张半宽入口卡。
class _HubEntryRow extends StatelessWidget {
  const _HubEntryRow({
    required this.historyValue,
    required this.onOpenLibrary,
    required this.onOpenHistory,
  });

  final String historyValue;
  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final cardHeight = textScale > 1.6
        ? 168.0
        : textScale > 1.1
        ? 138.0
        : 112.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 12) / 2;
        return Row(
          children: [
            SizedBox(
              width: cardWidth,
              child: _HubEntryCard(
                key: const ValueKey('training-hub-library'),
                height: cardHeight,
                icon: LucideIcons.dumbbell,
                title: '动作库',
                value: '按肌群浏览动作',
                onTap: onOpenLibrary,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: cardWidth,
              child: _HubEntryCard(
                key: const ValueKey('training-hub-history'),
                height: cardHeight,
                icon: LucideIcons.history,
                title: '历史',
                value: historyValue,
                onTap: onOpenHistory,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _HubEntryCard extends StatelessWidget {
  const _HubEntryCard({
    super.key,
    required this.height,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final double height;
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.panel),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.panel),
        onTap: onTap,
        child: Container(
          height: height,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 分析：浅青色横向色带，构图区别于其他入口。
class _HubAnalysisCard extends StatelessWidget {
  const _HubAnalysisCard({required this.valueText, required this.onTap});

  final String valueText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentSoft,
      borderRadius: BorderRadius.circular(AppRadius.panel),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.panel),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '肌群分析',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      valueText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.arrowRight,
                  color: AppColors.iconPrimary,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniOutlineButton extends StatelessWidget {
  const _MiniOutlineButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.action),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.iconPrimary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.action,
                    fontWeight: FontWeight.w600,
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

class _WeekDot extends StatelessWidget {
  const _WeekDot({
    required this.label,
    required this.active,
    required this.current,
  });

  final String label;
  final bool active;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: active ? AppColors.accent : Colors.transparent,
            border: active ? null : Border.all(color: AppColors.border),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}
