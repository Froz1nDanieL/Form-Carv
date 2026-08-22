part of '../../formcarv.dart';

class ExerciseListPage extends StatefulWidget {
  const ExerciseListPage({
    super.key,
    required this.api,
    this.pickMode = false,
    this.header,
  });

  final FormCarvApi api;
  final bool pickMode;
  final Widget? header;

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
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          if (widget.header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              child: widget.header!,
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
              child: AppNavigationControls(
                leading: widget.pickMode
                    ? _FlatIconButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: '返回',
                        onPressed: () => Navigator.of(context).maybePop(),
                      )
                    : null,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration:
                  _flatInputDecoration(
                    '搜索动作或肌群',
                    icon: Icons.search_rounded,
                  ).copyWith(
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close_rounded),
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
            height: 54,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return _CategoryPill(
                  label: Text(category.isEmpty ? '全部' : category),
                  selected: _category == category,
                  onTap: () {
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
                  color: AppColors.accent,
                  backgroundColor: AppColors.surface,
                  onRefresh: () async => _refresh(),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                    itemCount: exercises.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final exercise = exercises[index];
                      return _ExerciseLibraryTile(
                        exercise: exercise,
                        index: index,
                        onTap: () => _openExercise(exercise),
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

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Widget label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.action : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: selected ? AppColors.surface : AppColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
            child: label,
          ),
        ),
      ),
    );
  }
}

class _ExerciseLibraryTile extends StatelessWidget {
  const _ExerciseLibraryTile({
    required this.exercise,
    required this.index,
    required this.onTap,
  });

  final Exercise exercise;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const AppImagePlaceholder(width: 72, height: 72, borderRadius: 20),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.nameZh,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      exercise.primaryMuscle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.textPrimary,
              ),
            ],
          ),
        ),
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
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
        children: [
          AppNavigationControls(
            leading: _FlatIconButton(
              icon: Icons.arrow_back_rounded,
              tooltip: '返回',
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          const SizedBox(height: 28),
          Text(
            exercise.nameZh,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (exercise.nameEn.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              exercise.nameEn,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(height: 22),
          const AppImagePlaceholder(
            height: 220,
            width: double.infinity,
            borderRadius: AppRadius.panel,
          ),
          const SizedBox(height: 14),
          _FlatPanel(
            padding: const EdgeInsets.all(22),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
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
          const SizedBox(height: 14),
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
