import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/evaluation.dart';
import '../services/export_service_stub.dart'
    if (dart.library.html) '../services/export_service_web.dart'
    if (dart.library.io) '../services/export_service_io.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/app_ui.dart';
import '../widgets/kvantum_picker.dart';
import '../widgets/nav_bars.dart';
import '../widgets/project_editor_dialog.dart';
import 'analytics_tab.dart';
import 'data_tab.dart';
import 'projects_tab.dart';
import 'settings_tab.dart';

/// Каркас приложения: адаптивная навигация (капсульная/классическая,
/// нижняя панель на телефоне и боковой rail на планшете), шапка и 4 вкладки.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.state});

  final AppState state;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  final _export = ExportService();

  AppState get state => widget.state;

  Future<void> _openEditor([ProjectEvaluation? project]) async {
    final result = await showDialog<ProjectEvaluation>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProjectEditorDialog(
        project: project,
        kvantum: project?.kvantum ?? state.kvantum,
      ),
    );
    if (result == null) return;
    state.upsertProject(result);
    if (!mounted) return;
    showAppSnack(
      context,
      'Проект сохранён: ${result.totalScore.toStringAsFixed(1)} · '
      '${result.grade.label}',
    );
  }

  void _editProject(ProjectEvaluation project) => _openEditor(project);

  Future<void> _pickKvantum() async {
    final picked = await showKvantumPicker(context, current: state.kvantum);
    if (picked != null) state.setKvantum(picked);
  }

  Future<bool?> _showConfirm({
    required String title,
    required String message,
    required String confirmLabel,
    bool danger = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final p = AppPalette.of(dialogContext);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: p.outline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: p.ink2,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppPillButton(
                        label: 'Отмена',
                        variant: AppButtonVariant.ghost,
                        compact: true,
                        onTap: () => Navigator.of(dialogContext).pop(false),
                      ),
                      const SizedBox(width: 8),
                      AppPillButton(
                        label: confirmLabel,
                        variant: danger
                            ? AppButtonVariant.danger
                            : AppButtonVariant.primary,
                        compact: true,
                        onTap: () => Navigator.of(dialogContext).pop(true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(ProjectEvaluation project) async {
    final ok = await _showConfirm(
      title: 'Удалить проект?',
      message: 'Проект «${project.title}» и его оценка будут удалены.',
      confirmLabel: 'Удалить',
      danger: true,
    );
    if (ok == true) {
      state.deleteProject(project.id);
      if (mounted) showAppSnack(context, 'Проект удалён');
    }
  }

  Future<void> _exportCsv() async {
    if (state.projects.isEmpty) {
      showAppSnack(context, 'Нет проектов для CSV-экспорта');
      return;
    }
    final result = await _export.saveText(
      filename: 'kvantorium_eval_v3.csv',
      mimeType: 'text/csv;charset=utf-8',
      content: state.exportCsv(),
    );
    if (!mounted) return;
    showAppSnack(context, result.message);
  }

  Future<void> _exportJson() async {
    if (state.projects.isEmpty) {
      showAppSnack(context, 'Нет проектов для JSON-бэкапа');
      return;
    }
    final result = await _export.saveText(
      filename: 'kvantorium_backup_v3.json',
      mimeType: 'application/json',
      content: state.exportBackupJson(),
    );
    if (!mounted) return;
    showAppSnack(context, result.message);
  }

  Future<void> _exportPdf() async {
    if (state.projects.isEmpty) {
      showAppSnack(context, 'Нет проектов для PDF-отчёта');
      return;
    }
    final result = await _export.savePdfReport(
      filename: 'kvantorium_report.pdf',
      report: state.exportReportPayload(),
    );
    if (!mounted) return;
    showAppSnack(context, result.message);
  }

  Future<void> _importJson() async {
    final content = await _export.pickJsonText();
    if (!mounted) return;
    if (content == null || content.trim().isEmpty) {
      showAppSnack(context, 'Импорт JSON отменён или недоступен');
      return;
    }
    try {
      final normalized = content.replaceFirst('\uFEFF', '');
      final decoded = jsonDecode(normalized);
      List<dynamic> rawProjects = const [];
      String? importedExpert;
      if (decoded is Map<String, dynamic>) {
        if (decoded['projects'] is List) {
          rawProjects = decoded['projects'] as List;
        }
        importedExpert = decoded['expertName'] as String?;
      } else if (decoded is List) {
        rawProjects = decoded;
      }
      final imported = rawProjects
          .whereType<Map>()
          .map(
            (item) =>
                ProjectEvaluation.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
      if (imported.isEmpty) {
        showAppSnack(context, 'В JSON не найдено проектов для импорта');
        return;
      }
      final confirmed = await _showConfirm(
        title: 'Импортировать JSON?',
        message:
            'Текущие проекты будут заменены. Проектов в импорте: '
            '${imported.length}.',
        confirmLabel: 'Импортировать',
      );
      if (confirmed != true || !mounted) return;
      final count = await state.replaceProjects(
        imported,
        expertName: importedExpert,
      );
      if (!mounted) return;
      showAppSnack(context, 'Импортировано проектов: $count');
    } catch (_) {
      if (!mounted) return;
      showAppSnack(context, 'Не удалось прочитать JSON-файл');
    }
  }

  Future<void> _clearAll() async {
    if (state.projects.isEmpty && state.expertName.isEmpty) {
      showAppSnack(context, 'Нет данных для очистки');
      return;
    }
    final ok = await _showConfirm(
      title: 'Очистить все данные?',
      message:
          'Будут удалены все проекты, имя эксперта и выбранный квантум. '
          'Настройки оформления сохранятся.',
      confirmLabel: 'Очистить',
      danger: true,
    );
    if (ok != true) return;
    await state.clearAll();
    if (mounted) showAppSnack(context, 'Все данные очищены');
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final settings = state.settings;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 840;
        final compact = width < 600;
        final extendedRail = width >= 1200;
        final classicNav = settings.navStyle == NavStyle.classic;

        final tabs = <Widget>[
          ProjectsTab(
            state: state,
            onAdd: () => _openEditor(),
            onEdit: _editProject,
            onDelete: _confirmDelete,
          ),
          AnalyticsTab(state: state),
          DataTab(
            state: state,
            onExportCsv: _exportCsv,
            onExportJson: _exportJson,
            onExportPdf: _exportPdf,
            onImportJson: _importJson,
            onClearAll: _clearAll,
          ),
          SettingsTab(state: state, onPickKvantum: _pickKvantum),
        ];

        final title = switch (_tab) {
          0 =>
            state.expertName.isEmpty
                ? 'Кванториум Оценка'
                : 'Здравствуйте, ${state.expertName.split(' ').first}',
          1 => 'Аналитика',
          2 => 'Данные',
          _ => 'Настройки',
        };
        final subtitle = switch (_tab) {
          0 => 'Оценивание проектов · ${state.kvantum.label}',
          1 => 'Рейтинг и средние по компетенциям',
          2 => 'Экспорт, импорт и облако',
          _ => 'Внешний вид и профиль эксперта',
        };

        final body = Column(
          children: [
            AppHeader(
              title: title,
              subtitle: subtitle,
              state: state,
              compact: compact,
              onKvantumTap: _pickKvantum,
              onProfileTap: () => setState(() => _tab = 3),
            ),
            Expanded(
              child: IndexedStack(index: _tab, children: tabs),
            ),
          ],
        );

        return Scaffold(
          backgroundColor: p.background,
          floatingActionButton: (!wide && classicNav && _tab == 0)
              ? FloatingActionButton(
                  onPressed: () => _openEditor(),
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  child: const Icon(Icons.add_rounded),
                )
              : null,
          bottomNavigationBar: wide
              ? null
              : (classicNav
                    ? ClassicBottomNav(
                        index: _tab,
                        onSelect: (index) => setState(() => _tab = index),
                      )
                    : CapsuleBottomNav(
                        index: _tab,
                        onSelect: (index) => setState(() => _tab = index),
                        onAdd: () => _openEditor(),
                      )),
          body: SafeArea(
            bottom: wide,
            child: Row(
              children: [
                if (wide)
                  AppSideRail(
                    index: _tab,
                    onSelect: (index) => setState(() => _tab = index),
                    onAdd: () => _openEditor(),
                    capsule: !classicNav,
                    extended: extendedRail,
                  ),
                Expanded(child: body),
              ],
            ),
          ),
        );
      },
    );
  }
}
