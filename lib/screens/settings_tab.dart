import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/app_settings.dart';
import '../models/evaluation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_ui.dart';
import '../widgets/kvantum_logo.dart';

/// Вкладка «Настройки»: тема, акцент, навигация, компактность,
/// профиль эксперта, описание системы оценивания и «О приложении».
class SettingsTab extends StatelessWidget {
  const SettingsTab({
    super.key,
    required this.state,
    required this.onPickKvantum,
  });

  final AppState state;
  final VoidCallback onPickKvantum;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gutter = compact ? 16.0 : 24.0;
    final settings = state.settings;
    final k = state.kvantum;

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
      children: [
        const SectionLabel('Оформление'),
        const SizedBox(height: 8),
        AppCard(
          radius: 26,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SettingBlock(
                title: 'Тема',
                subtitle: 'Светлая, тёмная или как в системе',
                child: SegmentedControl<ThemeMode>(
                  values: const [
                    ThemeMode.system,
                    ThemeMode.light,
                    ThemeMode.dark,
                  ],
                  selected: settings.themeMode,
                  labelOf: (mode) => switch (mode) {
                    ThemeMode.system => 'Система',
                    ThemeMode.light => 'Светлая',
                    ThemeMode.dark => 'Тёмная',
                  },
                  onChanged: (mode) =>
                      state.updateSettings(settings.copyWith(themeMode: mode)),
                ),
              ),
              Divider(height: 24, color: p.outline),
              _SettingBlock(
                title: 'Акцент',
                subtitle: 'Цвета кнопок, диаграмм и hero-карточек',
                child: Row(
                  children: [
                    for (final accent in AccentPalette.values) ...[
                      Expanded(
                        child: _AccentOption(
                          palette: accent,
                          selected: settings.accent == accent,
                          onTap: () => state.updateSettings(
                            settings.copyWith(accent: accent),
                          ),
                        ),
                      ),
                      if (accent != AccentPalette.values.last)
                        const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Divider(height: 24, color: p.outline),
              _SettingBlock(
                title: 'Навигация',
                subtitle: 'Капсула с кнопкой «+» или классическая панель',
                child: SegmentedControl<NavStyle>(
                  values: NavStyle.values,
                  selected: settings.navStyle,
                  labelOf: (style) => style.label,
                  onChanged: (style) =>
                      state.updateSettings(settings.copyWith(navStyle: style)),
                ),
              ),
              Divider(height: 24, color: p.outline),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Компактные карточки',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Меньше высота карточек и без полосы компетенций',
                          style: TextStyle(fontSize: 12, color: p.ink2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppToggle(
                    value: settings.compactCards,
                    onChanged: (value) => state.updateSettings(
                      settings.copyWith(compactCards: value),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionLabel('Профиль эксперта'),
        const SizedBox(height: 8),
        AppCard(
          radius: 26,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  KvantumLogo(kvantum: k, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Квантум',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: p.ink2,
                          ),
                        ),
                        Text(
                          k.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                        Text(
                          k.tagline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11.5, color: p.ink2),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  AppPillButton(
                    label: 'Сменить',
                    compact: true,
                    variant: AppButtonVariant.tonal,
                    onTap: onPickKvantum,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: p.surface2,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: p.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Эксперт',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: p.ink2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.expertName.isEmpty
                          ? 'Не указан — введите имя на вкладке «Проекты»'
                          : state.expertName,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionLabel('Система оценивания'),
        const SizedBox(height: 8),
        AppCard(
          radius: 26,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'KvantoScore',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Шесть компетенций оцениваются по шкале 0–4. Веса зависят от '
                'квантума, их сумма всегда 6.5 — максимум 26.0 балла. Уровни: '
                '0–7 Начинающий, 8–13 Базовый, 14–19 Продвинутый, '
                '20–26 Экспертный.',
                style: TextStyle(fontSize: 12.5, height: 1.4, color: p.ink2),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final c in competencies)
                    AppTag(
                      '${c.name} ×${formatWeight(c.weightFor(k))}',
                      color: p.accentInk,
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionLabel('О приложении'),
        const SizedBox(height: 8),
        AppCard(
          radius: 26,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const BrandMark(size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Кванториум Оценка',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'v1.0.0 · Flutter · планшет-first · локальное хранение',
                      style: TextStyle(fontSize: 11.5, color: p.ink2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({
    required this.title,
    this.subtitle,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: p.ink,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: TextStyle(fontSize: 12, color: p.ink2)),
        ],
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _AccentOption extends StatelessWidget {
  const _AccentOption({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final AccentPalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected ? p.accent.withValues(alpha: 0.10) : p.surface2,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? p.accent : p.outline,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.swatch,
                boxShadow: [
                  BoxShadow(
                    color: palette.swatch.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: Colors.white,
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              palette.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: p.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
