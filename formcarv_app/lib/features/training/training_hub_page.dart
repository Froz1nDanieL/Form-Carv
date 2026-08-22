part of '../../formcarv.dart';

enum _TrainingSection { record, library, history, analysis }

class TrainingHubPage extends StatefulWidget {
  const TrainingHubPage({super.key, required this.api});

  final FormCarvApi api;

  @override
  State<TrainingHubPage> createState() => _TrainingHubPageState();
}

class _TrainingHubPageState extends State<TrainingHubPage> {
  _TrainingSection _section = _TrainingSection.record;

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _TrainingSection.values.indexOf(_section),
      children: [
        _WorkoutLauncherPage(
          api: widget.api,
          header: _TrainingHubHeader(
            selected: _section,
            onSelected: (section) => setState(() => _section = section),
          ),
        ),
        ExerciseListPage(
          api: widget.api,
          header: _TrainingHubHeader(
            selected: _section,
            onSelected: (section) => setState(() => _section = section),
          ),
        ),
        WorkoutHistoryPage(
          api: widget.api,
          header: _TrainingHubHeader(
            selected: _section,
            onSelected: (section) => setState(() => _section = section),
          ),
        ),
        MuscleAnalysisPage(
          api: widget.api,
          header: _TrainingHubHeader(
            selected: _section,
            onSelected: (section) => setState(() => _section = section),
          ),
        ),
      ],
    );
  }
}

class _TrainingHubHeader extends StatelessWidget {
  const _TrainingHubHeader({required this.selected, required this.onSelected});

  final _TrainingSection selected;
  final ValueChanged<_TrainingSection> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSegmentedControl<_TrainingSection>(
          values: const {
            _TrainingSection.record: '记录',
            _TrainingSection.library: '动作',
            _TrainingSection.history: '历史',
            _TrainingSection.analysis: '分析',
          },
          selected: selected,
          onSelected: onSelected,
        ),
      ],
    );
  }
}

class _WorkoutLauncherPage extends StatefulWidget {
  const _WorkoutLauncherPage({required this.api, required this.header});

  final FormCarvApi api;
  final Widget header;

  @override
  State<_WorkoutLauncherPage> createState() => _WorkoutLauncherPageState();
}

class _WorkoutLauncherPageState extends State<_WorkoutLauncherPage> {
  DateTime _date = DateTime.now();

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
      CupertinoPageRoute<void>(
        builder: (_) => WorkoutStartPage(api: widget.api),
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
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
          children: [
            widget.header,
            const SizedBox(height: 28),
            _TrainingPlanOverview(date: _date, onPickDate: _pickDate),
            const SizedBox(height: 24),
            _WorkoutLaunchCard(onStart: _startWorkout),
          ],
        ),
      ),
    );
  }
}

class _WorkoutLaunchCard extends StatelessWidget {
  const _WorkoutLaunchCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      color: AppColors.surfaceMuted,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('今日训练', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 14),
          Text('胸部 + 三头', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 12),
          Text(
            '预计 60 分钟',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: _FlatActionButton(
              label: '开始训练',
              icon: CupertinoIcons.arrow_right,
              onPressed: onStart,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrainingPlanOverview extends StatelessWidget {
  const _TrainingPlanOverview({required this.date, required this.onPickDate});

  final DateTime date;
  final VoidCallback onPickDate;

  @override
  Widget build(BuildContext context) {
    const days = ['一', '二', '三', '四', '五', '六', '日'];
    return Column(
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
              icon: Icons.calendar_month_rounded,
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
      ],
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
              Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.action,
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
