import 'package:flutter/material.dart';

import '../models/evaluation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_ui.dart';
import '../widgets/kvantum_logo.dart';

/// Вкладка «Аналитика»: лучший проект, средние по компетенциям, рейтинг
/// и распределение по уровням.
class AnalyticsTab extends StatelessWidget {
  const AnalyticsTab({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final gutter = compact ? 16.0 : 24.0;
    final projects = state.projects;

    if (projects.isEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
            radius: 28,
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Icon(
                    Icons.analytics_outlined,
                    size: 32,
                    color: p.accentInk,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Аналитика появится после первых проектов',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Добавьте проект на вкладке «Проекты» — здесь появятся '
                  'рейтинг, средние баллы и распределение уровней.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: p.ink2, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final ranked = state.rankedProjects;
    final best = ranked.first;
    final evaluated = projects.where((project) => project.isEvaluated).toList();

    final averages = <String, double>{};
    for (final competency in competencies) {
      if (evaluated.isEmpty) {
        averages[competency.id] = 0;
        continue;
      }
      var sum = 0;
      for (final project in evaluated) {
        sum += project.scores[competency.id] ?? 0;
      }
      averages[competency.id] = sum / evaluated.length;
    }

    final toneCounts = <GradeTone, int>{for (final g in grades) g.tone: 0};
    for (final project in projects) {
      toneCounts[project.grade.tone] =
          (toneCounts[project.grade.tone] ?? 0) + 1;
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 28),
      children: [
        _BestProjectCard(project: best),
        const SizedBox(height: 14),
        Row(
          children: [
            _AnalyticStat(label: 'Всего', value: '${projects.length}'),
            const SizedBox(width: 10),
            _AnalyticStat(label: 'Оценено', value: '${state.evaluatedCount}'),
            const SizedBox(width: 10),
            _AnalyticStat(
              label: 'Средний балл',
              value: state.averageScore.toStringAsFixed(1),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const SectionLabel('Среднее по компетенциям'),
        const SizedBox(height: 8),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            children: [
              for (final competency in competencies)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: compact ? 100 : 132,
                        child: Text(
                          competency.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _ProgressBar(
                          value: averages[competency.id]! / maxRawScore,
                          gradient: LinearGradient(
                            colors: [p.heroMid, p.accent],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 34,
                        child: Text(
                          averages[competency.id]!.toStringAsFixed(1),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionLabel('Рейтинг проектов'),
        const SizedBox(height: 8),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Column(
            children: [
              for (var i = 0; i < ranked.length; i++) ...[
                if (i > 0) Divider(height: 1, color: p.outline),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 30,
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i < 3 ? p.accent : p.surface2,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: i < 3 ? p.onAccent : p.ink2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      KvantumLogo(kvantum: ranked[i].kvantum, size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ranked[i].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: p.ink,
                              ),
                            ),
                            Text(
                              '${ranked[i].kvantum.label} · ${ranked[i].leader}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 11, color: p.ink2),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            ranked[i].totalScore.toStringAsFixed(1),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: p.ink,
                            ),
                          ),
                          Text(
                            ranked[i].grade.label,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: gradeColor(ranked[i].grade, p),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        const SectionLabel('Распределение по уровням'),
        const SizedBox(height: 8),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              for (final grade in grades.reversed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(
                          grade.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: p.ink,
                          ),
                        ),
                      ),
                      Expanded(
                        child: _ProgressBar(
                          value:
                              (toneCounts[grade.tone] ?? 0) / projects.length,
                          color: gradeColor(grade, p),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 26,
                        child: Text(
                          '${toneCounts[grade.tone] ?? 0}',
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: p.ink,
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
  }
}

class _BestProjectCard extends StatelessWidget {
  const _BestProjectCard({required this.project});

  final ProjectEvaluation project;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final heroText = p.heroText;
    return Container(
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ЛУЧШИЙ ПРОЕКТ',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: heroText.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  project.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                    color: heroText,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${project.kvantum.label} · ${project.leader}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    color: heroText.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    project.grade.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: heroText,
                    ),
                  ),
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
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -0.6,
                  color: heroText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '/ ${maxWeightedScore.toStringAsFixed(1)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: heroText.withValues(alpha: 0.72),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AnalyticStat extends StatelessWidget {
  const _AnalyticStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Expanded(
      child: AppCard(
        radius: 22,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  color: p.ink,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: p.ink2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, this.color, this.gradient});

  final double value;
  final Color? color;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: p.surface3,
        borderRadius: BorderRadius.circular(999),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: gradient == null ? color : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
