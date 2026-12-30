import 'package:flutter/material.dart';

import '../services/cloud_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_ui.dart';

/// Вкладка «Данные»: экспорт/импорт, очистка и подготовка к облаку.
class DataTab extends StatelessWidget {
  const DataTab({
    super.key,
    required this.state,
    required this.onExportCsv,
    required this.onExportJson,
    required this.onExportPdf,
    required this.onImportJson,
    required this.onClearAll,
  });

  final AppState state;
  final VoidCallback onExportCsv;
  final VoidCallback onExportJson;
  final VoidCallback onExportPdf;
  final VoidCallback onImportJson;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gutter = compact ? 16.0 : 24.0;
    const config = CloudConfig();

    return LayoutBuilder(
      builder: (context, constraints) {
        final two = constraints.maxWidth >= 620;
        final cardWidth = two
            ? (constraints.maxWidth - gutter * 2 - 12) / 2
            : constraints.maxWidth - gutter * 2;

        Widget tile(
          IconData icon,
          String title,
          String subtitle,
          VoidCallback onTap,
        ) {
          return SizedBox(
            width: cardWidth,
            child: AppCard(
              onTap: onTap,
              radius: 22,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, size: 21, color: p.accentInk),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: p.ink2,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: p.outlineStrong),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
          children: [
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [p.heroStart, p.heroMid, p.heroEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
                boxShadow: appHeroShadow(p),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ЭКСПОРТ И РЕЗЕРВНЫЕ КОПИИ',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                      color: p.heroText.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'CSV — для таблиц, JSON — для переноса, PDF — для отчёта',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                      color: p.heroText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Всё работает офлайн: файлы сохраняются на устройстве. '
                    'В будущем появится дублирование на сервер.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: p.heroText.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const SectionLabel('Файлы'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                tile(
                  Icons.table_view_rounded,
                  'CSV-таблица',
                  'kvantorium_eval_v3.csv · для Excel',
                  onExportCsv,
                ),
                tile(
                  Icons.backup_outlined,
                  'JSON-бэкап',
                  'Все проекты и настройки в одном файле',
                  onExportJson,
                ),
                tile(
                  Icons.description_outlined,
                  'PDF-отчёт',
                  compact ? 'PDF (Android)' : 'Нативный PDF (Android)',
                  onExportPdf,
                ),
                tile(
                  Icons.upload_file_outlined,
                  'Импорт JSON',
                  'Загрузить проекты из бэкапа',
                  onImportJson,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionLabel('Очистка'),
            const SizedBox(height: 8),
            AppCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Очистить все данные',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Удаляет проекты, имя эксперта и выбранный квантум на этом '
                    'устройстве. Настройки оформления сохранятся. Действие '
                    'требует подтверждения.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: p.ink2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppPillButton(
                    label: 'Очистить всё',
                    icon: Icons.delete_sweep_outlined,
                    variant: AppButtonVariant.danger,
                    compact: true,
                    onTap: onClearAll,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const SectionLabel('Синхронизация · подготовка'),
            const SizedBox(height: 8),
            AppCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: p.info.withValues(
                            alpha: p.isDark ? 0.20 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.cloud_outlined,
                          size: 22,
                          color: p.info,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Облачный профиль — скоро',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w800,
                                color: p.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              config.isConfigured
                                  ? 'Сервер: ${config.baseUrl}'
                                  : 'Локальный режим · сервер не задан',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11.5, color: p.ink2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    config.isConfigured
                        ? 'Адрес API задан при сборке. Вход, синхронизация '
                              'проектов и загрузка файлов появятся после '
                              'подключения серверной части.'
                        : 'Данные остаются на устройстве. Контракт API и слои '
                              'для будущей авторизации и файлов на сервере уже '
                              'подготовлены в коде — см. docs/SERVER_API.md.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.35,
                      color: p.ink2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      AppTag('Авторизация', color: Color(0xFF4C6FFF)),
                      AppTag(
                        'Синхронизация проектов',
                        color: Color(0xFF0E9AA7),
                      ),
                      AppTag('Файлы на сервере', color: Color(0xFF8E6CEF)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
