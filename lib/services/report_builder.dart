import 'dart:convert';

import '../core/format.dart';
import '../models/evaluation.dart';
import '../models/kvantum.dart';

/// CSV для Excel: BOM, разделитель «;», защита текстовых полей.
String buildCsv(List<ProjectEvaluation> projects, {String expertName = ''}) {
  final headers = [
    '#',
    'Квантум',
    'Тип',
    'Название',
    'Руководитель',
    'Авторы',
    ...competencies.map((item) => item.name),
    'Итого',
    'Уровень',
    'Комментарий',
    'Дата',
    'Формула расчёта',
  ];

  final rows = <String>[];
  for (var i = 0; i < projects.length; i++) {
    final project = projects[i];
    final k = project.kvantum;
    final formula = competencies
        .map(
          (item) =>
              '${project.scores[item.id] ?? 0}×${formatWeight(item.weightFor(k))}',
        )
        .join(' + ');
    final totalCsv = project.totalScore.toStringAsFixed(1).replaceAll('.', ',');
    final type = project.type == ProjectType.team
        ? 'Команда (${project.teamCount})'
        : 'Индивидуальный';
    rows.add(
      [
        '${i + 1}',
        k.label,
        type,
        project.title,
        project.leader,
        project.authors,
        ...competencies.map((item) => '${project.scores[item.id] ?? 0}'),
        totalCsv,
        project.grade.label,
        project.comment,
        formatDate(project.updatedAt),
        '$formula = $totalCsv',
      ].map(csvCell).join(';'),
    );
  }

  return '\uFEFF${[headers.map(csvCell).join(';'), ...rows].join('\n')}';
}

/// JSON-бэкап всех проектов (совместим с импортом).
String buildBackupJson(
  List<ProjectEvaluation> projects, {
  required String expertName,
  required Kvantum expertKvantum,
}) {
  return const JsonEncoder.withIndent('  ').convert({
    'version': '4.0-flutter',
    'exportDate': DateTime.now().toIso8601String(),
    'expertName': expertName,
    'expertKvantum': expertKvantum.id,
    'projectsCount': projects.length,
    'projects': projects.map((project) => project.toJson()).toList(),
  });
}

/// Данные для нативного PDF-отчёта (Android, MethodChannel).
Map<String, Object?> buildReportPayload(
  List<ProjectEvaluation> projects, {
  required String expertName,
  required int evaluatedCount,
  required double averageScore,
  Kvantum? expertKvantum,
}) {
  final ranked = [...projects]
    ..sort((a, b) => b.totalScore.compareTo(a.totalScore));
  return {
    'title': 'Кванториум',
    'subtitle': 'Система оценивания проектов',
    'expertName': expertName.isEmpty ? 'Не указан' : expertName,
    'date': formatDate(DateTime.now()),
    'projectsCount': projects.length,
    'evaluatedCount': evaluatedCount,
    'averageScore': averageScore.toStringAsFixed(1),
    'maxScore': maxWeightedScore.toStringAsFixed(1),
    'competencies': competencies
        .map(
          (item) => {
            'id': item.id,
            'name': item.name,
            'weight': formatWeight(item.weight),
          },
        )
        .toList(),
    'projects': [
      for (var i = 0; i < ranked.length; i++)
        {
          'rank': i + 1,
          'title': ranked[i].title,
          'leader': ranked[i].leader,
          'authors': ranked[i].authors,
          'type': ranked[i].type == ProjectType.team
              ? 'Команда (${ranked[i].teamCount})'
              : 'Индивидуальный',
          'kvantum': ranked[i].kvantum.label,
          'totalScore': ranked[i].totalScore.toStringAsFixed(1),
          'grade': ranked[i].grade.label,
          'comment': ranked[i].comment,
          'createdAt': formatDate(ranked[i].createdAt),
          'scores': competencies
              .map(
                (item) => {
                  'name': item.name,
                  'value': ranked[i].scores[item.id] ?? 0,
                },
              )
              .toList(),
        },
    ],
  };
}
