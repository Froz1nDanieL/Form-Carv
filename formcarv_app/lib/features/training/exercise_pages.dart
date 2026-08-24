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
  static const _pageSize = 30;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _bodyPart = '';
  ExerciseTaxonomy? _taxonomy;
  final _exercises = <Exercise>[];
  late Future<void> _future;
  var _hasMore = false;
  var _loadingMore = false;
  var _loadMoreFailed = false;
  var _queryVersion = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _future = _initialize();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final taxonomy = await widget.api.getExerciseTaxonomy();
    if (!mounted) return;
    setState(() => _taxonomy = taxonomy);
    await _loadFirstPage();
  }

  Future<List<Exercise>> _load({int? cursor}) {
    return widget.api.getExercises(
      keyword: _searchController.text,
      bodyPart: _bodyPart,
      cursor: cursor,
      limit: _pageSize,
    );
  }

  Future<void> _loadFirstPage() async {
    final version = ++_queryVersion;
    final page = await _load();
    if (version != _queryVersion) return;
    _exercises
      ..clear()
      ..addAll(page);
    _hasMore = page.length == _pageSize;
    _loadingMore = false;
    _loadMoreFailed = false;
  }

  Future<void> _refresh() {
    final future = _loadFirstPage();
    setState(() => _future = future);
    return future;
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 240) _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore || _exercises.isEmpty) return;
    final version = _queryVersion;
    setState(() {
      _loadingMore = true;
      _loadMoreFailed = false;
    });
    try {
      final page = await _load(cursor: _exercises.last.id);
      if (!mounted || version != _queryVersion) return;
      setState(() {
        _exercises.addAll(page);
        _hasMore = page.length == _pageSize;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || version != _queryVersion) return;
      setState(() {
        _loadingMore = false;
        _loadMoreFailed = true;
      });
    }
  }

  void _openExercise(Exercise exercise) {
    if (widget.pickMode) {
      Navigator.of(context).pop(exercise);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ExerciseDetailPage(exercise: exercise, taxonomy: _taxonomy!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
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
                  leading: _FlatIconButton(
                    icon: LucideIcons.arrowLeft,
                    tooltip: '返回',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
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
                      icon: LucideIcons.search,
                    ).copyWith(
                      suffixIcon: IconButton(
                        icon: const Icon(LucideIcons.x),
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
                itemCount: (_taxonomy?.bodyParts.length ?? 0) + 1,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = index == 0
                      ? null
                      : _taxonomy!.bodyParts[index - 1];
                  final code = item?.code ?? '';
                  return _CategoryPill(
                    label: Text(item?.nameZh ?? '全部'),
                    selected: _bodyPart == code,
                    onTap: () {
                      setState(() {
                        _bodyPart = code;
                        _future = _loadFirstPage();
                      });
                    },
                  );
                },
              ),
            ),
            Expanded(
              child: FutureBuilder<void>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return ErrorView(message: '动作库加载失败', onRetry: _refresh);
                  }
                  if (_exercises.isEmpty) {
                    return const EmptyState(title: '没有找到动作');
                  }
                  return RefreshIndicator(
                    color: AppColors.accent,
                    backgroundColor: AppColors.surface,
                    onRefresh: _refresh,
                    child: ListView.separated(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
                      itemCount:
                          _exercises.length +
                          ((_hasMore || _loadMoreFailed) ? 1 : 0),
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        if (index == _exercises.length) {
                          return Center(
                            child: _loadMoreFailed
                                ? TextButton(
                                    onPressed: _loadMore,
                                    child: const Text('加载失败，点击重试'),
                                  )
                                : const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: CircularProgressIndicator(),
                                  ),
                          );
                        }
                        final exercise = _exercises[index];
                        return _ExerciseLibraryTile(
                          exercise: exercise,
                          taxonomy: _taxonomy!,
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
      color: selected ? AppColors.buttonBackground : AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: DefaultTextStyle(
            style: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: selected
                  ? AppColors.buttonForeground
                  : AppColors.textPrimary,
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
    required this.taxonomy,
    required this.index,
    required this.onTap,
  });

  final Exercise exercise;
  final ExerciseTaxonomy taxonomy;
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
              const AppImagePlaceholder(
                width: 72,
                height: 72,
                borderRadius: 20,
              ),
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
                      taxonomy.muscleNameZh(exercise.primaryMuscle),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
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

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({
    super.key,
    required this.exercise,
    required this.taxonomy,
  });

  final Exercise exercise;
  final ExerciseTaxonomy taxonomy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 34),
        children: [
          AppNavigationControls(
            leading: _FlatIconButton(
              icon: LucideIcons.arrowLeft,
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
                    MetaChip(label: taxonomy.bodyPartNameZh(exercise.bodyPart)),
                    MetaChip(
                      label: taxonomy.muscleNameZh(exercise.primaryMuscle),
                    ),
                    MetaChip(
                      label: taxonomy.equipmentNameZh(exercise.equipment),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          InfoTile(
            label: '目标肌群',
            value: taxonomy.muscleNameZh(exercise.primaryMuscle),
          ),
          InfoTile(
            label: '辅助肌群',
            value: taxonomy.muscleNamesZh(exercise.secondaryMuscles).join('、'),
          ),
          InfoTile(
            label: '器械',
            value: taxonomy.equipmentNameZh(exercise.equipment),
          ),
          InfoTile(label: '动作说明', value: exercise.instructions),
        ],
      ),
    );
  }
}
