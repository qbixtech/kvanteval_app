import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'models/evaluation.dart';
import 'services/export_service_stub.dart'
    if (dart.library.html) 'services/export_service_web.dart'
    if (dart.library.io) 'services/export_service_io.dart';
import 'services/storage_service_stub.dart'
    if (dart.library.html) 'services/storage_service_web.dart'
    if (dart.library.io) 'services/storage_service_io.dart';
import 'widgets/radar_chart.dart';

void main() {
  runApp(const KvantoriumEvalApp());
}

class KvantoriumEvalApp extends StatefulWidget {
  const KvantoriumEvalApp({super.key});

  @override
  State<KvantoriumEvalApp> createState() => _KvantoriumEvalAppState();
}

class _KvantoriumEvalAppState extends State<KvantoriumEvalApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Кванториум Оценка',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: EvalHomePage(
        themeMode: _themeMode,
        onThemeChanged: (mode) => setState(() => _themeMode = mode),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: brightness,
        ).copyWith(
          primary: isDark ? const Color(0xFFE5E7EB) : const Color(0xFF111827),
          secondary: const Color(0xFF0EA5E9),
          tertiary: const Color(0xFF22C55E),
          surface: isDark ? const Color(0xFF111111) : const Color(0xFFF8FAFC),
          surfaceContainer: isDark ? const Color(0xFF181818) : Colors.white,
          surfaceContainerHighest: isDark
              ? const Color(0xFF242424)
              : const Color(0xFFEFF6FF),
          outlineVariant: isDark
              ? const Color(0xFF3A3A3A)
              : const Color(0xFFD7DEE8),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      fontFamily: 'Roboto',
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: scheme.surfaceContainer,
        foregroundColor: scheme.onSurface,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainer,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}

class EvalHomePage extends StatefulWidget {
  const EvalHomePage({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;

  @override
  State<EvalHomePage> createState() => _EvalHomePageState();
}

class _EvalHomePageState extends State<EvalHomePage> {
  final _storage = StorageService();
  final _export = ExportService();
  final _expertController = TextEditingController();

  List<ProjectEvaluation> _projects = [];
  String _expertName = '';
  int _tabIndex = 0;
  bool _isLoading = true;
  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    _load();
    _expertController.addListener(() {
      _expertName = _expertController.text.trim();
      _scheduleSave();
    });
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _expertController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await _storage.load();
    if (!mounted) return;

    final rawProjects = data?['projects'];
    setState(() {
      _expertName = (data?['expertName'] as String?) ?? '';
      _expertController.text = _expertName;
      _projects = rawProjects is List
          ? rawProjects
                .whereType<Map>()
                .map(
                  (json) => ProjectEvaluation.fromJson(
                    Map<String, dynamic>.from(json),
                  ),
                )
                .where((project) => project.title.isNotEmpty)
                .toList()
          : [];
      _isLoading = false;
    });
  }

  void _scheduleSave() {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 250), _saveNow);
  }

  Future<void> _saveNow() async {
    await _storage.save({
      'version': '3.0-flutter',
      'expertName': _expertName,
      'lastUpdated': DateTime.now().toIso8601String(),
      'projects': _projects.map((project) => project.toJson()).toList(),
    });
  }

  int get _evaluatedCount =>
      _projects.where((project) => project.isEvaluated).length;

  double get _averageScore {
    if (_projects.isEmpty) return 0;
    return _projects.fold<double>(
          0,
          (sum, project) => sum + project.totalScore,
        ) /
        _projects.length;
  }

  Future<void> _openEditor([ProjectEvaluation? project]) async {
    final result = await showDialog<ProjectEvaluation>(
      context: context,
      barrierDismissible: false,
      builder: (context) => ProjectEditorDialog(project: project),
    );

    if (result == null) return;
    setState(() {
      final index = _projects.indexWhere((item) => item.id == result.id);
      if (index == -1) {
        _projects.add(result);
      } else {
        _projects[index] = result;
      }
      _projects.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    });
    _scheduleSave();
  }

  Future<void> _deleteProject(ProjectEvaluation project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить проект?'),
        content: Text(
          'Проект «${project.title}» будет удалён из локального списка.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    setState(() => _projects.removeWhere((item) => item.id == project.id));
    _scheduleSave();
  }

  Future<void> _clearAllData() async {
    if (_projects.isEmpty && _expertName.isEmpty) {
      _showMessage('Нет данных для очистки');
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Очистить все данные?'),
        content: const Text(
          'Будут удалены все проекты, оценки, комментарии и имя эксперта на этом устройстве.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton.tonalIcon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_sweep_outlined),
            label: const Text('Очистить'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() {
      _projects = [];
      _expertName = '';
      _expertController.clear();
    });
    await _saveNow();
    if (!mounted) return;
    _showMessage('Данные очищены');
  }

  Future<void> _exportCsv() => _saveExport(
    filename: 'kvantorium_eval_v3.csv',
    mimeType: 'text/csv;charset=utf-8',
    content: _buildCsv(),
    emptyMessage: 'Нет проектов для CSV-экспорта',
  );

  Future<void> _exportJson() => _saveExport(
    filename: 'kvantorium_backup_v3.json',
    mimeType: 'application/json',
    content: const JsonEncoder.withIndent('  ').convert({
      'version': '3.0-flutter',
      'exportDate': DateTime.now().toIso8601String(),
      'expertName': _expertName,
      'projectsCount': _projects.length,
      'projects': _projects.map((project) => project.toJson()).toList(),
    }),
    emptyMessage: 'Нет проектов для резервной копии',
  );

  Future<void> _importJson() async {
    final content = await _export.pickJsonText();
    if (!mounted) return;

    if (content == null) {
      _showMessage('Импорт JSON отменён или недоступен');
      return;
    }

    try {
      final normalizedContent = content.startsWith('\uFEFF')
          ? content.substring(1)
          : content;
      final decoded = jsonDecode(normalizedContent);
      final payload = decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{'projects': decoded};
      final rawProjects = payload['projects'];
      if (rawProjects is! List) {
        throw const FormatException('В файле нет массива projects');
      }

      final importedProjects =
          rawProjects
              .whereType<Map>()
              .map(
                (json) =>
                    ProjectEvaluation.fromJson(Map<String, dynamic>.from(json)),
              )
              .where((project) => project.title.isNotEmpty)
              .toList()
            ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      if (importedProjects.isEmpty) {
        _showMessage('В JSON не найдено проектов для импорта');
        return;
      }

      final confirmed = await _confirmJsonImport(importedProjects.length);
      if (!mounted || !confirmed) return;

      final expertName = (payload['expertName'] as String?)?.trim() ?? '';
      setState(() {
        _projects = importedProjects;
        if (expertName.isNotEmpty) {
          _expertName = expertName;
          _expertController.text = expertName;
        }
      });
      await _saveNow();
      if (!mounted) return;
      _showMessage('Импортировано проектов: ${importedProjects.length}');
    } catch (error) {
      _showMessage('Не удалось импортировать JSON: $error');
    }
  }

  Future<void> _exportReport() async {
    if (_projects.isEmpty) {
      _showMessage('Нет проектов для PDF-отчёта');
      return;
    }

    final result = await _export.savePdfReport(
      filename: 'kvantorium_report.pdf',
      report: _buildReportPayload(),
    );
    if (!mounted) return;
    _showMessage(result.message);
  }

  Future<bool> _confirmJsonImport(int count) async {
    if (_projects.isEmpty) return true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Импортировать JSON?'),
        content: Text(
          'Текущий список будет заменён данными из файла. Проектов в импорте: $count.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Импортировать'),
          ),
        ],
      ),
    );

    return confirmed == true;
  }

  Future<void> _saveExport({
    required String filename,
    required String mimeType,
    required String content,
    required String emptyMessage,
  }) async {
    if (_projects.isEmpty) {
      _showMessage(emptyMessage);
      return;
    }

    final result = await _export.saveText(
      filename: filename,
      mimeType: mimeType,
      content: content,
    );
    if (!mounted) return;
    _showMessage(result.message);
  }

  Map<String, Object?> _buildReportPayload() {
    final rankedProjects = _sortedByScore();
    return {
      'title': 'Кванториум',
      'subtitle': 'Система оценивания проектов',
      'expertName': _expertName.isEmpty ? 'Не указан' : _expertName,
      'date': _formatDate(DateTime.now()),
      'projectsCount': _projects.length,
      'evaluatedCount': _evaluatedCount,
      'averageScore': _averageScore.toStringAsFixed(1),
      'maxScore': maxWeightedScore.toStringAsFixed(1),
      'competencies': competencies
          .map(
            (item) => {
              'id': item.id,
              'name': item.name,
              'weight': _formatWeight(item.weight),
            },
          )
          .toList(),
      'projects': rankedProjects.asMap().entries.map((entry) {
        final project = entry.value;
        return {
          'rank': entry.key + 1,
          'title': project.title,
          'leader': project.leader,
          'authors': project.authors,
          'type': project.type == ProjectType.team
              ? 'Команда (${project.teamCount})'
              : 'Индивидуальный',
          'totalScore': project.totalScore.toStringAsFixed(1),
          'grade': project.grade.label,
          'comment': project.comment,
          'createdAt': _formatDate(project.createdAt),
          'scores': competencies
              .map(
                (item) => {
                  'name': item.name,
                  'value': project.scores[item.id] ?? 0,
                },
              )
              .toList(),
        };
      }).toList(),
    };
  }

  String _buildCsv() {
    final headers = [
      '#',
      'Тип',
      'Название',
      'Руководитель',
      'Авторы',
      ...competencies.map(
        (item) => '${item.name} (×${_formatWeight(item.weight)})',
      ),
      'Итого',
      'Уровень',
      'Комментарий',
      'Дата',
      'Формула расчёта',
    ];

    final rows = _projects.asMap().entries.map((entry) {
      final index = entry.key + 1;
      final project = entry.value;
      final type = project.type == ProjectType.team
          ? 'Команда (${project.teamCount})'
          : 'Индивидуальный';
      final formula = competencies
          .map(
            (item) =>
                '${project.scores[item.id] ?? 0}×${_formatWeight(item.weight)}',
          )
          .join(' + ');
      final total = project.totalScore.toStringAsFixed(1);
      final totalCsv = total.replaceAll('.', ',');

      return [
        '$index',
        type,
        project.title,
        project.leader,
        project.authors,
        ...competencies.map((item) => '${project.scores[item.id] ?? 0}'),
        totalCsv,
        project.grade.label,
        project.comment,
        _formatDate(project.createdAt),
        '$formula = $totalCsv',
      ].map(_csvCell).join(';');
    });

    return '\uFEFF${[headers.map(_csvCell).join(';'), ...rows].join('\n')}';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  List<ProjectEvaluation> _sortedByScore() {
    return [..._projects]..sort((a, b) => b.totalScore.compareTo(a.totalScore));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      floatingActionButton: _tabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add),
              label: const Text('Проект'),
            )
          : null,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.surface,
              Color.alphaBlend(
                colors.secondary.withValues(alpha: 0.06),
                colors.surface,
              ),
              colors.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 720;
                    return Column(
                      children: [
                        _HeaderBar(
                          expertController: _expertController,
                          themeMode: widget.themeMode,
                          onThemeChanged: widget.onThemeChanged,
                          onCsv: _exportCsv,
                          onJson: _exportJson,
                          onImportJson: _importJson,
                          onReport: _exportReport,
                          onClear: _clearAllData,
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              if (isWide)
                                NavigationRail(
                                  selectedIndex: _tabIndex,
                                  onDestinationSelected: (index) =>
                                      setState(() => _tabIndex = index),
                                  labelType: NavigationRailLabelType.all,
                                  destinations: const [
                                    NavigationRailDestination(
                                      icon: Icon(Icons.assignment_outlined),
                                      selectedIcon: Icon(Icons.assignment),
                                      label: Text('Проекты'),
                                    ),
                                    NavigationRailDestination(
                                      icon: Icon(Icons.analytics_outlined),
                                      selectedIcon: Icon(Icons.analytics),
                                      label: Text('Аналитика'),
                                    ),
                                  ],
                                ),
                              Expanded(
                                child: CustomScrollView(
                                  slivers: [
                                    SliverPadding(
                                      padding: EdgeInsets.fromLTRB(
                                        isWide ? 28 : 16,
                                        18,
                                        isWide ? 28 : 16,
                                        isWide
                                            ? 32
                                            : _tabIndex == 0
                                            ? 160
                                            : 112,
                                      ),
                                      sliver: SliverToBoxAdapter(
                                        child: _tabIndex == 0
                                            ? ProjectsView(
                                                projects: _projects,
                                                total: _projects.length,
                                                evaluated: _evaluatedCount,
                                                average: _averageScore,
                                                onAdd: () => _openEditor(),
                                                onEdit: _openEditor,
                                                onDelete: _deleteProject,
                                              )
                                            : AnalyticsView(
                                                projects: _projects,
                                              ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
      bottomNavigationBar: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 720) return const SizedBox.shrink();
          return NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) => setState(() => _tabIndex = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.assignment_outlined),
                selectedIcon: Icon(Icons.assignment),
                label: 'Проекты',
              ),
              NavigationDestination(
                icon: Icon(Icons.analytics_outlined),
                selectedIcon: Icon(Icons.analytics),
                label: 'Аналитика',
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.expertController,
    required this.themeMode,
    required this.onThemeChanged,
    required this.onCsv,
    required this.onJson,
    required this.onImportJson,
    required this.onReport,
    required this.onClear,
  });

  final TextEditingController expertController;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeChanged;
  final VoidCallback onCsv;
  final VoidCallback onJson;
  final VoidCallback onImportJson;
  final VoidCallback onReport;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainer.withValues(alpha: 0.96),
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.outlineVariant)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 900;
            final title = Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/logo-it.png',
                    width: 42,
                    height: 42,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.school, size: 42),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Кванториум',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                      Text(
                        'Система оценивания проектов',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final expertField = SizedBox(
              width: compact ? double.infinity : 300,
              child: TextField(
                controller: expertController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Эксперт',
                  prefixIcon: Icon(Icons.person_outline),
                  isDense: true,
                ),
              ),
            );

            final actions = Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                IconButton.filledTonal(
                  tooltip: 'Экспорт CSV',
                  onPressed: onCsv,
                  icon: const Icon(Icons.table_view),
                ),
                IconButton.filledTonal(
                  tooltip: 'Резервная копия JSON',
                  onPressed: onJson,
                  icon: const Icon(Icons.backup_outlined),
                ),
                IconButton.filledTonal(
                  tooltip: 'Импорт JSON',
                  onPressed: onImportJson,
                  icon: const Icon(Icons.upload_file_outlined),
                ),
                IconButton.filledTonal(
                  tooltip: 'PDF-отчёт',
                  onPressed: onReport,
                  icon: const Icon(Icons.description_outlined),
                ),
                IconButton.filledTonal(
                  tooltip: 'Очистить всё',
                  style: IconButton.styleFrom(
                    backgroundColor: colors.errorContainer,
                    foregroundColor: colors.onErrorContainer,
                  ),
                  onPressed: onClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
                IconButton.filledTonal(
                  tooltip: themeMode == ThemeMode.dark
                      ? 'Светлая тема'
                      : 'Тёмная тема',
                  onPressed: () => onThemeChanged(
                    themeMode == ThemeMode.dark
                        ? ThemeMode.light
                        : ThemeMode.dark,
                  ),
                  icon: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.light_mode
                        : Icons.dark_mode,
                  ),
                ),
              ],
            );

            if (compact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  title,
                  const SizedBox(height: 12),
                  expertField,
                  const SizedBox(height: 12),
                  actions,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: title),
                expertField,
                const SizedBox(width: 12),
                actions,
              ],
            );
          },
        ),
      ),
    );
  }
}

class ProjectsView extends StatelessWidget {
  const ProjectsView({
    super.key,
    required this.projects,
    required this.total,
    required this.evaluated,
    required this.average,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final List<ProjectEvaluation> projects;
  final int total;
  final int evaluated;
  final double average;
  final VoidCallback onAdd;
  final ValueChanged<ProjectEvaluation> onEdit;
  final ValueChanged<ProjectEvaluation> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'Проекты',
          subtitle:
              'Оценивание по 6 компетенциям, максимум ${maxWeightedScore.toStringAsFixed(1)} балла',
          action: FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add),
            label: const Text('Добавить проект'),
          ),
        ),
        const SizedBox(height: 16),
        _StatsGrid(
          items: [
            StatItem('Всего', '$total', Icons.folder_copy_outlined),
            StatItem('Оценено', '$evaluated', Icons.verified_outlined),
            StatItem(
              'Средний балл',
              average.toStringAsFixed(1),
              Icons.speed_outlined,
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (projects.isEmpty)
          EmptyProjects(onAdd: onAdd)
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final columns = width >= 1040
                  ? 3
                  : width >= 620
                  ? 2
                  : 1;
              if (columns == 1) {
                return Column(
                  children: [
                    for (final project in projects) ...[
                      ProjectCard(
                        project: project,
                        onEdit: () => onEdit(project),
                        onDelete: () => onDelete(project),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              }
              const gap = 14.0;
              final cardWidth = (width - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final project in projects)
                    SizedBox(
                      width: cardWidth,
                      child: ProjectCard(
                        project: project,
                        onEdit: () => onEdit(project),
                        onDelete: () => onDelete(project),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class EmptyProjects extends StatelessWidget {
  const EmptyProjects({super.key, required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
        child: Column(
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 64,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              'Нет проектов',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Добавьте первый проект, чтобы начать оценивание и увидеть аналитику.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Добавить проект'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.onEdit,
    required this.onDelete,
  });

  final ProjectEvaluation project;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _TypeBadge(project: project),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _GradeBadge(grade: project.grade),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        project.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        project.leader,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      project.totalScore.toStringAsFixed(1),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontFeatures: const [],
                          ),
                    ),
                    Text(
                      '/ ${maxWeightedScore.toStringAsFixed(1)}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Center(
              child: RadarChart(
                scores: project.scores,
                size: 128,
                showLabels: false,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: competencies.map((item) {
                return Chip(
                  visualDensity: VisualDensity.compact,
                  label: Text('${item.name}: ${project.scores[item.id] ?? 0}'),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Text(
              'Авторы: ${project.authors}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            if (project.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(color: colors.primary, width: 3),
                  ),
                ),
                child: Text(
                  project.comment,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Изменить'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  tooltip: 'Удалить',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ProjectEditorDialog extends StatefulWidget {
  const ProjectEditorDialog({super.key, this.project});

  final ProjectEvaluation? project;

  @override
  State<ProjectEditorDialog> createState() => _ProjectEditorDialogState();
}

class _ProjectEditorDialogState extends State<ProjectEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _leaderController;
  late final TextEditingController _authorsController;
  late final TextEditingController _commentController;
  late Map<String, int> _scores;
  late ProjectType _type;
  late int _teamCount;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    _titleController = TextEditingController(text: project?.title ?? '');
    _leaderController = TextEditingController(text: project?.leader ?? '');
    _authorsController = TextEditingController(text: project?.authors ?? '');
    _commentController = TextEditingController(text: project?.comment ?? '');
    _scores = project == null
        ? emptyScores()
        : Map<String, int>.from(project.scores);
    _type = project?.type ?? ProjectType.individual;
    _teamCount = math.max(2, project?.teamCount ?? 2);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _leaderController.dispose();
    _authorsController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = calculateTotalScore(_scores);
    final grade = gradeFor(total);
    final colors = Theme.of(context).colorScheme;
    final compactDialog = MediaQuery.sizeOf(context).width < 520;
    return Dialog(
      insetPadding: EdgeInsets.all(compactDialog ? 10 : 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 860),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                compactDialog ? 14 : 20,
                compactDialog ? 14 : 18,
                compactDialog ? 8 : 12,
                compactDialog ? 8 : 12,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.project == null
                          ? 'Оценка проекта'
                          : 'Редактирование проекта',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Закрыть',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Divider(color: colors.outlineVariant, height: 1),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.all(compactDialog ? 12 : 20),
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Название проекта',
                        prefixIcon: Icon(Icons.title),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _leaderController,
                      decoration: const InputDecoration(
                        labelText: 'Руководитель',
                        prefixIcon: Icon(Icons.supervisor_account_outlined),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _authorsController,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Авторы',
                        prefixIcon: Icon(Icons.groups_outlined),
                      ),
                      validator: _required,
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text('Индивидуальный'),
                          selected: _type == ProjectType.individual,
                          avatar: const Icon(Icons.person_outline),
                          onSelected: (_) =>
                              setState(() => _type = ProjectType.individual),
                        ),
                        ChoiceChip(
                          label: const Text('Командный'),
                          selected: _type == ProjectType.team,
                          avatar: const Icon(Icons.groups_outlined),
                          onSelected: (_) =>
                              setState(() => _type = ProjectType.team),
                        ),
                        if (_type == ProjectType.team)
                          SizedBox(
                            width: 150,
                            child: DropdownButtonFormField<int>(
                              initialValue: _teamCount,
                              decoration: const InputDecoration(
                                labelText: 'Участников',
                              ),
                              items: [
                                for (var count = 2; count <= 20; count++)
                                  DropdownMenuItem(
                                    value: count,
                                    child: Text('$count'),
                                  ),
                              ],
                              onChanged: (value) =>
                                  setState(() => _teamCount = value ?? 2),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Компетенции',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...competencies.map(
                      (competency) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: CompetencyScoreTile(
                          competency: competency,
                          type: _type,
                          value: _scores[competency.id] ?? 0,
                          onChanged: (value) =>
                              setState(() => _scores[competency.id] = value),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _commentController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Комментарий эксперта',
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _TotalPreview(total: total, grade: grade, scores: _scores),
                  ],
                ),
              ),
            ),
            Divider(color: colors.outlineVariant, height: 1),
            Padding(
              padding: EdgeInsets.all(compactDialog ? 10 : 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Отмена'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Сохранить'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? value) {
    return value == null || value.trim().isEmpty ? 'Заполните поле' : null;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    final original = widget.project;
    Navigator.of(context).pop(
      ProjectEvaluation(
        id: original?.id ?? now.microsecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        leader: _leaderController.text.trim(),
        authors: _authorsController.text.trim(),
        type: _type,
        teamCount: _type == ProjectType.team ? _teamCount : 1,
        scores: Map<String, int>.from(_scores),
        comment: _commentController.text.trim(),
        createdAt: original?.createdAt ?? now,
        updatedAt: now,
      ),
    );
  }
}

class CompetencyScoreTile extends StatelessWidget {
  const CompetencyScoreTile({
    super.key,
    required this.competency,
    required this.type,
    required this.value,
    required this.onChanged,
  });

  final Competency competency;
  final ProjectType type;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final descriptions = descriptionsFor(competency, type);
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    competency.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  'x${competency.weight}',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var score = 0; score <= maxRawScore; score++) ...[
                  if (score > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _ScoreButton(
                      label: score == 0 ? '—' : '$score',
                      selected: value == score,
                      onTap: () => onChanged(score),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Text(
                descriptions[value],
                key: ValueKey('${competency.id}-$value-$type'),
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreButton extends StatelessWidget {
  const _ScoreButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onPrimaryContainer : colors.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryContainer
              : colors.surfaceContainerHighest.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _TotalPreview extends StatelessWidget {
  const _TotalPreview({
    required this.total,
    required this.grade,
    required this.scores,
  });

  final double total;
  final Grade grade;
  final Map<String, int> scores;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;
          final score = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Итого', style: TextStyle(color: colors.onSurfaceVariant)),
              Text(
                '${total.toStringAsFixed(1)} / ${maxWeightedScore.toStringAsFixed(1)}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              _GradeBadge(grade: grade),
            ],
          );
          final radar = RadarChart(scores: scores, size: compact ? 190 : 220);
          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                score,
                const SizedBox(height: 12),
                Center(child: radar),
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: score),
              radar,
            ],
          );
        },
      ),
    );
  }
}

class AnalyticsView extends StatelessWidget {
  const AnalyticsView({super.key, required this.projects});

  final List<ProjectEvaluation> projects;

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            children: [
              Icon(
                Icons.analytics_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'Аналитика появится после добавления проектов',
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      );
    }

    final sorted = [...projects]
      ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
    final average =
        projects.fold<double>(0, (sum, project) => sum + project.totalScore) /
        projects.length;
    final best = sorted.first;
    final competencyAverages = competencies.map((competency) {
      final sum = projects.fold<int>(
        0,
        (value, project) => value + (project.scores[competency.id] ?? 0),
      );
      return MapEntry(competency, sum / projects.length);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'Аналитика',
          subtitle: 'Рейтинг, средние значения и распределение уровней',
        ),
        const SizedBox(height: 16),
        _StatsGrid(
          items: [
            StatItem(
              'Всего проектов',
              '${projects.length}',
              Icons.folder_copy_outlined,
            ),
            StatItem(
              'Средний балл',
              average.toStringAsFixed(1),
              Icons.speed_outlined,
            ),
            StatItem(
              'Лучший проект',
              best.title,
              Icons.workspace_premium_outlined,
            ),
          ],
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardTitle('Рейтинг проектов'),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('#')),
                      DataColumn(label: Text('Проект')),
                      DataColumn(label: Text('Тип')),
                      DataColumn(label: Text('Балл')),
                      DataColumn(label: Text('Уровень')),
                    ],
                    rows: sorted.asMap().entries.map((entry) {
                      final project = entry.value;
                      return DataRow(
                        cells: [
                          DataCell(Text('${entry.key + 1}')),
                          DataCell(Text(project.title)),
                          DataCell(Text(project.type.compactLabel)),
                          DataCell(Text(project.totalScore.toStringAsFixed(1))),
                          DataCell(_GradeBadge(grade: project.grade)),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardTitle('Среднее по компетенциям'),
                const SizedBox(height: 12),
                ...competencyAverages.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _AverageBar(
                      competency: entry.key,
                      value: entry.value,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardTitle('Распределение по уровням'),
                const SizedBox(height: 12),
                ...grades.map((grade) {
                  final count = projects
                      .where((project) => project.grade.label == grade.label)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _GradeDistributionRow(
                      grade: grade,
                      count: count,
                      total: projects.length,
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AverageBar extends StatelessWidget {
  const _AverageBar({required this.competency, required this.value});

  final Competency competency;
  final double value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final percent = (value / maxRawScore).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${competency.name} x${competency.weight}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text('${value.toStringAsFixed(2)} / $maxRawScore'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            minHeight: 9,
            value: percent,
            backgroundColor: colors.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }
}

class _GradeDistributionRow extends StatelessWidget {
  const _GradeDistributionRow({
    required this.grade,
    required this.count,
    required this.total,
  });

  final Grade grade;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = gradeColor(grade);
    final percent = total == 0 ? 0.0 : count / total;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.42),
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 34,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  grade.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$count',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
              ),
              Text(
                ' / $total',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: percent,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 44,
                child: Text(
                  '${(percent * 100).toStringAsFixed(0)}%',
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 640;
        final content = Column(
          crossAxisAlignment: compact
              ? CrossAxisAlignment.stretch
              : CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        );

        final action = this.action;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              content,
              if (action != null) ...[const SizedBox(height: 12), action],
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: content),
            ?action,
          ],
        );
      },
    );
  }
}

class StatItem {
  const StatItem(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.items});

  final List<StatItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;
        final gap = isWide ? 12.0 : 10.0;
        final cardWidth = isWide
            ? (constraints.maxWidth - gap * (items.length - 1)) / items.length
            : constraints.maxWidth;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                child: _StatCard(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.item});

  final StatItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 108),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest.withValues(alpha: 0.62),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item.icon, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.max,
                  children: [
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          item.value,
                          maxLines: 1,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                fontWeight: FontWeight.w900,
                                height: 1.0,
                              ),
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
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.project});

  final ProjectEvaluation project;

  @override
  Widget build(BuildContext context) {
    final label = project.type == ProjectType.team
        ? 'Команда: ${project.teamCount}'
        : project.type.label;
    return Chip(
      visualDensity: VisualDensity.compact,
      avatar: Icon(
        project.type == ProjectType.team
            ? Icons.groups_outlined
            : Icons.person_outline,
      ),
      label: Text(label),
    );
  }
}

class _GradeBadge extends StatelessWidget {
  const _GradeBadge({required this.grade});

  final Grade grade;

  @override
  Widget build(BuildContext context) {
    final color = gradeColor(grade);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        grade.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

Color gradeColor(Grade grade) {
  return switch (grade.tone) {
    GradeTone.beginner => const Color(0xFFF59E0B),
    GradeTone.basic => const Color(0xFFCA8A04),
    GradeTone.advanced => const Color(0xFF16A34A),
    GradeTone.expert => const Color(0xFF2563EB),
  };
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
    );
  }
}

String _formatDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(date.day)}.${two(date.month)}.${date.year} ${two(date.hour)}:${two(date.minute)}';
}

String _formatWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(1);
  }
  return value.toString();
}

String _csvCell(String value) {
  final normalized = value
      .replaceAll('\r\n', ' ')
      .replaceAll('\n', ' ')
      .replaceAll('\r', ' ')
      .trim();
  return '"${normalized.replaceAll('"', '""')}"';
}
