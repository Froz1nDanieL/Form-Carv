part of '../../formcarv.dart';

class MuscleAnalysisPage extends StatefulWidget {
  const MuscleAnalysisPage({super.key, required this.api, this.header});

  final FormCarvApi api;
  final Widget? header;

  @override
  State<MuscleAnalysisPage> createState() => _MuscleAnalysisPageState();
}

class _MuscleAnalysisPageState extends State<MuscleAnalysisPage> {
  _AnalysisPeriod _period = _AnalysisPeriod.last7Days;
  DateTimeRange? _customRange;
  late Future<MuscleVolumeAnalysis> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<MuscleVolumeAnalysis> _load() async {
    final workouts = await widget.api.getWorkouts();
    final exercises = await widget.api.getExercises();
    return analyzeMuscleVolume(
      workouts: workouts,
      exercises: exercises,
      range: _rangeFor(DateTime.now()),
    );
  }

  MuscleAnalysisRange _rangeFor(DateTime now) {
    return switch (_period) {
      _AnalysisPeriod.last7Days => MuscleAnalysisRange.last7Days(now),
      _AnalysisPeriod.last30Days => MuscleAnalysisRange.last30Days(now),
      _AnalysisPeriod.thisWeek => MuscleAnalysisRange.thisWeek(now),
      _AnalysisPeriod.lastWeek => MuscleAnalysisRange.lastWeek(now),
      _AnalysisPeriod.custom => MuscleAnalysisRange(
        start: _customRange?.start ?? MuscleAnalysisRange.last7Days(now).start,
        end: _customRange?.end ?? MuscleAnalysisRange.last7Days(now).end,
      ),
    };
  }

  void _setPeriod(_AnalysisPeriod period) async {
    if (period == _AnalysisPeriod.custom) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2020),
        lastDate: DateTime(2035),
        initialDateRange:
            _customRange ??
            DateTimeRange(
              start: DateTime.now().subtract(const Duration(days: 6)),
              end: DateTime.now(),
            ),
      );
      if (picked == null) {
        return;
      }
      _customRange = picked;
    }
    setState(() {
      _period = period;
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<MuscleVolumeAnalysis>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorView(
                message: '肌群分析加载失败',
                onRetry: () => _setPeriod(_period),
              );
            }
            final analysis = snapshot.data!;
            final visibleResults = analysis.results
                .where((item) => item.weightedHardSets > 0)
                .toList();
            return ListView(
              padding: EdgeInsets.zero,
              children: [
                if (widget.header == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                    child: AppNavigationControls(
                      leading: _FlatIconButton(
                        icon: LucideIcons.arrowLeft,
                        tooltip: '返回',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                    child: widget.header!,
                  ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 54,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    scrollDirection: Axis.horizontal,
                    itemCount: _AnalysisPeriod.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final period = _AnalysisPeriod.values[index];
                      return _CategoryPill(
                        label: Text(_periodLabel(period)),
                        selected: _period == period,
                        onTap: () => _setPeriod(period),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: _MuscleAnalysisSummary(analysis: analysis),
                ),
                const SizedBox(height: 16),
                if (visibleResults.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22),
                    child: _FlatPanel(
                      color: AppColors.sky,
                      padding: EdgeInsets.all(24),
                      child: Text(
                        '当前周期还没有可分析的训练记录。完成训练后，这里会显示各肌群训练量。',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 34),
                    child: Column(
                      children: [
                        for (final result in visibleResults)
                          _MuscleVolumeCard(
                            result: result,
                            onTap: () => _showContributionSheet(result),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showContributionSheet(MuscleVolumeResult result) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${result.muscle}贡献动作',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                if (result.contributions.isEmpty)
                  const Text('暂无贡献动作')
                else
                  for (final contribution in result.contributions)
                    _FlatPanel(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              contribution.exerciseName,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            '${contribution.weightedSets.toStringAsFixed(1)} 组 · ${(contribution.share * 100).round()}%',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum _AnalysisPeriod { last7Days, last30Days, thisWeek, lastWeek, custom }

String _periodLabel(_AnalysisPeriod period) {
  return switch (period) {
    _AnalysisPeriod.last7Days => '最近7天',
    _AnalysisPeriod.last30Days => '最近30天',
    _AnalysisPeriod.thisWeek => '本周',
    _AnalysisPeriod.lastWeek => '上周',
    _AnalysisPeriod.custom => '自定义',
  };
}

class _MuscleAnalysisSummary extends StatelessWidget {
  const _MuscleAnalysisSummary({required this.analysis});

  final MuscleVolumeAnalysis analysis;

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      color: AppColors.accentSoft,
      padding: const EdgeInsets.all(22),
      child: _SummaryValue(
        label: '当前周期有效组',
        value: analysis.totalWeightedSets.toStringAsFixed(1),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MuscleVolumeCard extends StatelessWidget {
  const _MuscleVolumeCard({required this.result, required this.onTap});

  final MuscleVolumeResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      result.muscle,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _StatusPill(label: _statusLabel(result.status)),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                '${result.weightedHardSets.toStringAsFixed(1)} 有效组',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

String _statusLabel(MuscleVolumeStatus status) {
  return switch (status) {
    MuscleVolumeStatus.low => '不足',
    MuscleVolumeStatus.balanced => '合理',
    MuscleVolumeStatus.high => '偏高',
  };
}
