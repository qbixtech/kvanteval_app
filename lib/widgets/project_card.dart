import 'package:flutter/material.dart';

import '../models/evaluation.dart';
import '../theme/app_theme.dart';
import 'app_ui.dart';
import 'kvantum_logo.dart';

/// Карточка проекта для сетки. Лёгкая: без радара, только 6 мини-сегментов
/// компетенций (без тяжёлой отрисовки на каждую карточку списка).
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    super.key,
    required this.project,
    required this.compact,
    required this.onEdit,
    required this.onDelete,
  });

  final ProjectEvaluation project;
  final bool compact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final k = project.kvantum;
    final grade = project.grade;
    final gColor = gradeColor(grade, p);
    final kvColor = p.isDark
        ? Color.lerp(k.color, Colors.white, 0.25)!
        : k.color;
    final typeLabel = project.type == ProjectType.team
        ? 'Команда ${project.teamCount}'
        : 'Индивидуальный';

    return AppCard(
      onTap: onEdit,
      radius: compact ? 20 : 24,
      padding: EdgeInsets.all(compact ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KvantumLogo(kvantum: k, size: compact ? 34 : 38),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k.short.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: kvColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: compact ? 14 : 15.5,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        color: p.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppTag(grade.label, color: gColor),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${project.leader} · $typeLabel',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: p.ink2,
            ),
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                project.totalScore.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: compact ? 24 : 28,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -0.4,
                  color: p.ink,
                ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  '/ ${maxWeightedScore.toStringAsFixed(1)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: p.ink2,
                  ),
                ),
              ),
              const Spacer(),
              if (!compact) _CompetencyStrip(scores: project.scores),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.edit_outlined, size: 15, color: p.accentInk),
                      const SizedBox(width: 4),
                      Text(
                        'Изменить',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: p.accentInk,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              AppIconButton(
                icon: Icons.delete_outline_rounded,
                size: 32,
                iconSize: 17,
                color: p.error,
                background: p.error.withValues(alpha: p.isDark ? 0.18 : 0.10),
                onTap: onDelete,
                tooltip: 'Удалить',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CompetencyStrip extends StatelessWidget {
  const _CompetencyStrip({required this.scores});

  final Map<String, int> scores;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final label = competencies
        .map((c) => '${c.name}: ${scores[c.id] ?? 0}')
        .join(', ');
    return Semantics(
      label: 'Компетенции: $label',
      child: SizedBox(
        width: 70,
        height: 8,
        child: Row(
          children: [
            for (var i = 0; i < competencies.length; i++)
              Expanded(
                child: Container(
                  height: 8,
                  margin: EdgeInsets.only(
                    right: i == competencies.length - 1 ? 0 : 3,
                  ),
                  decoration: BoxDecoration(
                    color: scoreSegmentColor(
                      scores[competencies[i].id] ?? 0,
                      p,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
