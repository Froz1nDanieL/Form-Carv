part of '../../formcarv.dart';

class WorkoutStartPage extends StatefulWidget {
  const WorkoutStartPage({super.key, required this.api, this.header});

  final FormCarvApi api;
  final Widget? header;

  @override
  State<WorkoutStartPage> createState() => _WorkoutStartPageState();
}

class _WorkoutStartPageState extends State<WorkoutStartPage> {
  final _titleController = TextEditingController(text: '胸部训练');
  final _durationController = TextEditingController(text: '60');
  final _notesController = TextEditingController();
  final List<DraftWorkoutExercise> _exercises = [];
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    _notesController.dispose();
    super.dispose();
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

  Future<void> _addExercise() async {
    final exercise = await Navigator.of(context).push<Exercise>(
      MaterialPageRoute(
        builder: (_) => ExerciseListPage(api: widget.api, pickMode: true),
      ),
    );
    if (exercise == null) {
      return;
    }
    setState(() {
      _exercises.add(
        DraftWorkoutExercise(
          exercise: exercise,
          orderIndex: _exercises.length + 1,
        ),
      );
    });
  }

  Future<void> _finishWorkout() async {
    if (_exercises.isEmpty) {
      _showSnack('请先添加至少一个动作');
      return;
    }
    setState(() => _saving = true);
    try {
      final request = CreateWorkoutRequest(
        title: _titleController.text.trim().isEmpty
            ? '训练记录'
            : _titleController.text.trim(),
        workoutDate: _formatDate(_date),
        durationMinutes: int.tryParse(_durationController.text.trim()),
        notes: _notesController.text.trim(),
        exercises: _exercises
            .map(
              (exercise) => WorkoutExerciseRequest(
                exerciseId: exercise.exercise.id,
                exerciseName: exercise.exercise.nameZh,
                orderIndex: exercise.orderIndex,
                sets: exercise.sets
                    .map(
                      (set) => WorkoutSetRequest(
                        setIndex: set.setIndex,
                        weight: set.weight,
                        reps: set.reps,
                        rpe: set.rpe,
                        isWarmup: set.isWarmup,
                      ),
                    )
                    .toList(),
              ),
            )
            .toList(),
      );
      await widget.api.createWorkout(request);
      if (!mounted) {
        return;
      }
      setState(() {
        _exercises.clear();
        _notesController.clear();
      });
      _showSnack('训练已保存');
    } catch (_) {
      _showSnack('保存失败，请确认后端已启动');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
        children: [
          widget.header ??
              AppNavigationControls(
                leading: _FlatIconButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: '返回',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
          const SizedBox(height: 30),
          Text(
            '训练记录',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _titleController,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
            decoration: _darkInputDecoration(
              '训练标题',
              icon: LucideIcons.fileEdit,
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxWidth < 330 ||
                  MediaQuery.textScalerOf(context).scale(17) > 24;
              final dateButton = _FlatActionButton(
                label: _formatDate(_date),
                icon: LucideIcons.calendarDays,
                onPressed: _pickDate,
              );
              final durationField = TextField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
                decoration: _darkInputDecoration('时长（分钟）'),
              );
              if (compact) {
                return Column(
                  children: [
                    dateButton,
                    const SizedBox(height: 16),
                    durationField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: dateButton),
                  const SizedBox(width: 16),
                  SizedBox(width: 132, child: durationField),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            minLines: 3,
            maxLines: 5,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: _darkInputDecoration('备注', icon: LucideIcons.fileText),
          ),
          const SizedBox(height: 24),
          _FlatActionButton(
            label: '添加动作',
            icon: LucideIcons.plus,
            onPressed: _addExercise,
          ),
          const SizedBox(height: 24),
          if (_exercises.isEmpty)
            const EmptyState(title: '还没有添加动作')
          else
            for (final exercise in _exercises)
              DraftExerciseCard(
                draft: exercise,
                onChanged: () => setState(() {}),
                onRemove: () => setState(() => _exercises.remove(exercise)),
              ),
          const SizedBox(height: 18),
          _FlatActionButton(
            label: '完成训练',
            icon: LucideIcons.check,
            loading: _saving,
            onPressed: _finishWorkout,
          ),
        ],
      ),
    );
  }
}

class WorkoutHistoryPage extends StatefulWidget {
  const WorkoutHistoryPage({super.key, required this.api, this.header});

  final FormCarvApi api;
  final Widget? header;

  @override
  State<WorkoutHistoryPage> createState() => _WorkoutHistoryPageState();
}

class _WorkoutHistoryPageState extends State<WorkoutHistoryPage> {
  late Future<List<WorkoutResponse>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.api.getWorkouts();
  }

  void _refresh() {
    setState(() => _future = widget.api.getWorkouts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: FutureBuilder<List<WorkoutResponse>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ErrorView(message: '训练历史加载失败', onRetry: _refresh);
            }
            final workouts = snapshot.data ?? [];
            if (workouts.isEmpty) {
              return ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (widget.header == null)
                    AppNavigationControls(
                      leading: _FlatIconButton(
                        icon: LucideIcons.arrowLeft,
                        tooltip: '返回',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      trailing: _FlatIconButton(
                        icon: LucideIcons.refreshCw,
                        tooltip: '刷新',
                        onPressed: _refresh,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                      child: widget.header!,
                    ),
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: _FlatPanel(
                      color: AppColors.surface,
                      padding: const EdgeInsets.all(26),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            LucideIcons.history,
                            color: AppColors.textPrimary,
                            size: 34,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            '还没有训练记录',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '完成一次训练后，历史页面会展示训练时长和动作详情。',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }
            return RefreshIndicator(
              color: AppColors.accent,
              backgroundColor: AppColors.surface,
              onRefresh: () async => _refresh(),
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
                itemCount: workouts.length + 1,
                separatorBuilder: (_, index) =>
                    SizedBox(height: index == 0 ? 24 : 12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return widget.header ??
                        AppNavigationControls(
                          leading: _FlatIconButton(
                            icon: LucideIcons.arrowLeft,
                            tooltip: '返回',
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          trailing: _FlatIconButton(
                            icon: LucideIcons.refreshCw,
                            tooltip: '刷新',
                            onPressed: _refresh,
                          ),
                        );
                  }
                  final workout = workouts[index - 1];
                  return _WorkoutHistoryTile(
                    workout: workout,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkoutDetailPage(
                            workoutId: workout.id,
                            api: widget.api,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WorkoutHistoryTile extends StatelessWidget {
  const _WorkoutHistoryTile({required this.workout, required this.onTap});

  final WorkoutResponse workout;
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
          child: Row(
            children: [
              const Icon(
                LucideIcons.zap,
                color: AppColors.iconPrimary,
                size: 26,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      workout.workoutDate,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(LucideIcons.arrowRight, color: AppColors.textPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkoutDetailPage extends StatelessWidget {
  const WorkoutDetailPage({
    super.key,
    required this.workoutId,
    required this.api,
  });

  final int workoutId;
  final FormCarvApi api;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FutureBuilder<WorkoutResponse>(
        future: api.getWorkout(workoutId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const EmptyState(title: '训练详情加载失败');
          }
          final workout = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
            children: [
              AppNavigationControls(
                leading: _FlatIconButton(
                  icon: LucideIcons.arrowLeft,
                  tooltip: '返回',
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                workout.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${workout.workoutDate} · ${workout.durationMinutes ?? 0} 分钟',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
              if (workout.notes.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(workout.notes),
              ],
              const SizedBox(height: 28),
              for (final exercise in workout.exercises)
                _FlatPanel(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: AppColors.surface,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exerciseName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      for (final set in exercise.sets) SetSummaryRow(set: set),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class DraftExerciseCard extends StatelessWidget {
  const DraftExerciseCard({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.onRemove,
  });

  final DraftWorkoutExercise draft;
  final VoidCallback onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.panel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppImagePlaceholder(
                width: 76,
                height: 76,
                borderRadius: 20,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      draft.exercise.nameZh,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _DraftMetaPill(label: '${draft.sets.length} 组'),
                        _DraftMetaPill(label: draft.exercise.primaryMuscle),
                        _DraftMetaPill(label: draft.exercise.equipment),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                color: AppColors.iconSecondary,
                icon: const Icon(LucideIcons.trash2),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final set in draft.sets)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                      ),
                      child: Text(
                        '#${set.setIndex}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                  ),
                  _SetValueField(
                    label: 'kg',
                    initialValue: _numberText(set.weight),
                    onChanged: (value) {
                      set.weight = double.tryParse(value);
                      onChanged();
                    },
                  ),
                  _SetValueField(
                    label: '次数',
                    initialValue: set.reps.toString(),
                    onChanged: (value) {
                      set.reps = int.tryParse(value);
                      onChanged();
                    },
                  ),
                  _SetValueField(
                    label: '强度',
                    initialValue: _numberText(set.rpe),
                    onChanged: (value) {
                      set.rpe = double.tryParse(value);
                      onChanged();
                    },
                  ),
                  _WarmupPill(
                    selected: set.isWarmup,
                    onTap: () {
                      set.isWarmup = !set.isWarmup;
                      onChanged();
                    },
                  ),
                  IconButton(
                    onPressed: draft.sets.length == 1
                        ? null
                        : () {
                            draft.sets.remove(set);
                            draft.renumberSets();
                            onChanged();
                          },
                    color: AppColors.iconSecondary,
                    icon: const Icon(LucideIcons.minusCircle),
                  ),
                ],
              ),
            ),
          _FlatActionButton(
            label: '添加一组',
            icon: LucideIcons.plus,
            onPressed: () {
              draft.addSet();
              onChanged();
            },
          ),
        ],
      ),
    );
  }
}

class _DraftMetaPill extends StatelessWidget {
  const _DraftMetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _SetValueField extends StatelessWidget {
  const _SetValueField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
  });

  final String label;
  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      child: TextFormField(
        initialValue: initialValue,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w900,
        ),
        decoration: _darkInputDecoration(label).copyWith(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        onChanged: onChanged,
      ),
    );
  }
}

class _WarmupPill extends StatelessWidget {
  const _WarmupPill({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.buttonBackground : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Text(
            '热身',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected
                  ? AppColors.buttonForeground
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class DraftWorkoutExercise {
  DraftWorkoutExercise({required this.exercise, required this.orderIndex})
    : sets = [DraftWorkoutSet(setIndex: 1)];

  final Exercise exercise;
  final int orderIndex;
  final List<DraftWorkoutSet> sets;

  void addSet() {
    sets.add(DraftWorkoutSet(setIndex: sets.length + 1));
  }

  void renumberSets() {
    for (var i = 0; i < sets.length; i++) {
      sets[i].setIndex = i + 1;
    }
  }
}

class DraftWorkoutSet {
  DraftWorkoutSet({
    required this.setIndex,
    this.weight = 0,
    this.reps = 8,
    this.rpe = 8,
    this.isWarmup = false,
  });

  int setIndex;
  double? weight;
  int? reps;
  double? rpe;
  bool isWarmup;
}

class InfoTile extends StatelessWidget {
  const InfoTile({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return _FlatPanel(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: AppColors.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(value.isEmpty ? '-' : value),
        ],
      ),
    );
  }
}

class MetaChip extends StatelessWidget {
  const MetaChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        label.isEmpty ? '-' : label,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}

class SetSummaryRow extends StatelessWidget {
  const SetSummaryRow({super.key, required this.set});

  final WorkoutSetResponse set;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.chip),
              ),
              child: Text(
                '#${set.setIndex}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          Expanded(
            child: Text(
              '${set.weight ?? 0} kg x ${set.reps ?? 0}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            '强度 ${set.rpe ?? 0}${set.isWarmup ? ' · 热身' : ''}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      title: message,
      action: SecondaryButton(
        label: '重试',
        icon: LucideIcons.refreshCw,
        onPressed: onRetry,
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _numberText(num? value) {
  if (value == null) {
    return '';
  }
  if (value % 1 == 0) {
    return value.toInt().toString();
  }
  return value.toString();
}
