import 'package:flutter/material.dart';

import 'app/app_colors.dart';
import 'app/theme.dart';
import 'app/ui_components.dart';
import 'models/exercise.dart';
import 'models/workout.dart';
import 'services/formcarv_api.dart';

void main() {
  runApp(FormCarvApp());
}

class FormCarvApp extends StatelessWidget {
  FormCarvApp({super.key, FormCarvApi? api}) : api = api ?? FormCarvApi();

  final FormCarvApi api;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FormCarv 肌刻',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: MainShell(api: api),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.api});

  final FormCarvApi api;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        api: widget.api,
        onStartWorkout: () => setState(() => _index = 2),
      ),
      ExerciseListPage(api: widget.api),
      WorkoutStartPage(api: widget.api),
      WorkoutHistoryPage(api: widget.api),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '首页',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: '动作',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_task_outlined),
            selectedIcon: Icon(Icons.add_task),
            label: '训练',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '历史',
          ),
        ],
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.api, required this.onStartWorkout});

  final FormCarvApi api;
  final VoidCallback onStartWorkout;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<String> _healthFuture;

  @override
  void initState() {
    super.initState();
    _healthFuture = widget.api.health();
  }

  Future<void> _refresh() async {
    setState(() => _healthFuture = widget.api.health());
    await _healthFuture;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FormCarv 肌刻')),
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.card,
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const SectionTitle(
              title: '训练记录 MVP',
              subtitle: '动作库、训练记录、历史回看。少一点干扰，多一点长期积累。',
            ),
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.today_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '今日训练',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    '记录重量、次数和 RPE，保留每一次渐进超负荷的证据。',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: PrimaryButton(
                      label: '开始训练',
                      icon: Icons.play_arrow_rounded,
                      onPressed: widget.onStartWorkout,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: const [
                Expanded(
                  child: StatCard(label: '本周训练', value: '0 次'),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatCard(label: '训练容量', value: '0 kg'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: const [
                Expanded(
                  child: StatCard(label: '连续天数', value: '0 天', accent: true),
                ),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatCard(label: '重点肌群', value: '待记录'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FutureBuilder<String>(
              future: _healthFuture,
              builder: (context, snapshot) {
                final connected = snapshot.hasData && snapshot.data!.isNotEmpty;
                return AppCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      connected
                          ? Icons.check_circle_outline
                          : Icons.error_outline,
                      color: connected ? AppColors.primary : AppColors.danger,
                    ),
                    title: const Text('后端健康检查'),
                    subtitle: Text(
                      snapshot.connectionState == ConnectionState.waiting
                          ? '连接中...'
                          : snapshot.hasError
                          ? '无法连接后端，请确认 Spring Boot 已启动'
                          : snapshot.data!,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseListPage extends StatefulWidget {
  const ExerciseListPage({super.key, required this.api, this.pickMode = false});

  final FormCarvApi api;
  final bool pickMode;

  @override
  State<ExerciseListPage> createState() => _ExerciseListPageState();
}

class _ExerciseListPageState extends State<ExerciseListPage> {
  final _searchController = TextEditingController();
  final _categories = const ['', '胸部', '背部', '肩部', '腿部', '手臂'];
  String _category = '';
  late Future<List<Exercise>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<List<Exercise>> _load() {
    return widget.api.getExercises(
      keyword: _searchController.text,
      category: _category,
    );
  }

  void _refresh() {
    setState(() => _future = _load());
  }

  void _openExercise(Exercise exercise) {
    if (widget.pickMode) {
      Navigator.of(context).pop(exercise);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ExerciseDetailPage(exercise: exercise)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pickMode ? '选择动作' : '动作库')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: '搜索动作或肌群',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  color: AppColors.textSecondary,
                  onPressed: () {
                    _searchController.clear();
                    _refresh();
                  },
                ),
              ),
              onSubmitted: (_) => _refresh(),
            ),
          ),
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return ChoiceChip(
                  label: Text(category.isEmpty ? '全部' : category),
                  selected: _category == category,
                  onSelected: (_) {
                    setState(() {
                      _category = category;
                      _future = _load();
                    });
                  },
                );
              },
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Exercise>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ErrorView(message: '动作库加载失败', onRetry: _refresh);
                }
                final exercises = snapshot.data ?? [];
                if (exercises.isEmpty) {
                  return const EmptyState(title: '没有找到动作');
                }
                return RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.card,
                  onRefresh: () async => _refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      return AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: 14,
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(exercise.nameZh),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              children: [
                                MetaChip(label: exercise.primaryMuscle),
                                MetaChip(label: exercise.equipment),
                                MetaChip(label: exercise.difficulty),
                              ],
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _openExercise(exercise),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({super.key, required this.exercise});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(exercise.nameZh)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.nameZh,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  exercise.nameEn,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    MetaChip(label: exercise.category),
                    MetaChip(label: exercise.primaryMuscle),
                    MetaChip(label: exercise.equipment),
                    MetaChip(label: exercise.difficulty),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InfoTile(label: '目标肌群', value: exercise.primaryMuscle),
          InfoTile(label: '辅助肌群', value: exercise.secondaryMuscles),
          InfoTile(label: '器械', value: exercise.equipment),
          InfoTile(label: '难度', value: exercise.difficulty),
          InfoTile(label: '动作说明', value: exercise.instructions),
          InfoTile(label: '常见错误', value: exercise.commonMistakes),
        ],
      ),
    );
  }
}

class WorkoutStartPage extends StatefulWidget {
  const WorkoutStartPage({super.key, required this.api});

  final FormCarvApi api;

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
      appBar: AppBar(title: const Text('开始训练')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SectionTitle(title: '当前训练', subtitle: '先选动作，再记录重量、次数和 RPE。'),
          AppCard(
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: '训练标题'),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: _formatDate(_date),
                        icon: Icons.calendar_month,
                        onPressed: _pickDate,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 120,
                      child: TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: '分钟'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: '备注'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SecondaryButton(
            label: '添加动作',
            icon: Icons.add,
            onPressed: _addExercise,
          ),
          const SizedBox(height: AppSpacing.md),
          if (_exercises.isEmpty)
            const EmptyState(title: '还没有动作。添加一个动作后开始记录训练组。')
          else
            for (final exercise in _exercises)
              DraftExerciseCard(
                draft: exercise,
                onChanged: () => setState(() {}),
                onRemove: () => setState(() => _exercises.remove(exercise)),
              ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: '完成训练',
            icon: Icons.check_rounded,
            loading: _saving,
            onPressed: _finishWorkout,
          ),
        ],
      ),
    );
  }
}

class WorkoutHistoryPage extends StatefulWidget {
  const WorkoutHistoryPage({super.key, required this.api});

  final FormCarvApi api;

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
      appBar: AppBar(
        title: const Text('训练历史'),
        actions: [
          IconButton(
            onPressed: _refresh,
            color: AppColors.textSecondary,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<WorkoutResponse>>(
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
            return EmptyState(
              title: '还没有训练记录',
              action: SecondaryButton(
                label: '刷新',
                icon: Icons.refresh,
                onPressed: _refresh,
              ),
            );
          }
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.card,
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: workouts.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final workout = workouts[index];
                return AppCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(workout.title),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${workout.workoutDate} · ${workout.durationMinutes ?? 0} 分钟 · 详情查看动作',
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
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
                  ),
                );
              },
            ),
          );
        },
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
      appBar: AppBar(title: const Text('训练详情')),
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
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${workout.workoutDate} · ${workout.durationMinutes ?? 0} 分钟',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (workout.notes.isNotEmpty) ...[
                      const Divider(height: AppSpacing.xl),
                      Text(workout.notes),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final exercise in workout.exercises)
                AppCard(
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  draft.exercise.nameZh,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: onRemove,
                color: AppColors.danger,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg),
          for (final set in draft.sets)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      '#${set.setIndex}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: TextFormField(
                      initialValue: _numberText(set.weight),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'kg'),
                      onChanged: (value) {
                        set.weight = double.tryParse(value);
                        onChanged();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: TextFormField(
                      initialValue: set.reps.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: '次数'),
                      onChanged: (value) {
                        set.reps = int.tryParse(value);
                        onChanged();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 92,
                    child: TextFormField(
                      initialValue: _numberText(set.rpe),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'RPE'),
                      onChanged: (value) {
                        set.rpe = double.tryParse(value);
                        onChanged();
                      },
                    ),
                  ),
                  FilterChip(
                    label: const Text('热身'),
                    selected: set.isWarmup,
                    onSelected: (value) {
                      set.isWarmup = value;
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
                    color: AppColors.danger,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                ],
              ),
            ),
          SecondaryButton(
            label: '添加一组',
            icon: Icons.add,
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
    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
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
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.border),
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
            child: Text(
              '#${set.setIndex}',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: AppColors.primary),
            ),
          ),
          Expanded(
            child: Text(
              '${set.weight ?? 0} kg x ${set.reps ?? 0}',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
          Text(
            'RPE ${set.rpe ?? 0}${set.isWarmup ? ' · 热身' : ''}',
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
        icon: Icons.refresh,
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
