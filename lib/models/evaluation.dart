import 'dart:math' as math;

import 'kvantum.dart';

enum ProjectType {
  individual,
  team;

  String get label => switch (this) {
    ProjectType.individual => 'Индивидуальный',
    ProjectType.team => 'Командный',
  };

  String get compactLabel => switch (this) {
    ProjectType.individual => 'Инд.',
    ProjectType.team => 'Команда',
  };

  static ProjectType fromJson(String? value) {
    return value == 'team' ? ProjectType.team : ProjectType.individual;
  }
}

class Competency {
  const Competency({
    required this.id,
    required this.name,
    required this.weight,
    required this.descriptions,
  });

  final String id;
  final String name;

  /// Базовый (универсальный) вес компетенции.
  /// Для конкретного квантума вес берётся из [Kvantum.weights].
  final double weight;
  final List<String> descriptions;

  double weightFor(Kvantum kvantum) => kvantum.weights[id] ?? weight;
}

class Grade {
  const Grade({
    required this.min,
    required this.max,
    required this.label,
    required this.tone,
  });

  final double min;
  final double max;
  final String label;
  final GradeTone tone;
}

enum GradeTone { beginner, basic, advanced, expert }

const int maxRawScore = 4;

const List<Competency> competencies = [
  Competency(
    id: 'product',
    name: 'Продукт',
    weight: 1.5,
    descriptions: [
      'Продукт не представлен или неработоспособен',
      'Есть прототип, но он не завершён',
      'Продукт работает, есть базовый функционал',
      'Полноценный продукт, хорошая завершённость',
      'Отличный продукт, превосходит ожидания',
    ],
  ),
  Competency(
    id: 'tech',
    name: 'Технологии',
    weight: 1.5,
    descriptions: [
      'Технологии не использованы или применены минимально',
      'Базовое использование одного-двух инструментов',
      'Применены изученные технологии, есть рабочие решения',
      'Сложная интеграция нескольких технологий',
      'Инновации, оптимизация, продвинутый стек',
    ],
  ),
  Competency(
    id: 'research',
    name: 'Исследование',
    weight: 1.0,
    descriptions: [
      'Исследование не проведено',
      'Поверхностный анализ, мало источников',
      'Есть анализ и обоснование части решений',
      'Глубокий анализ и обоснование всех решений',
      'Научный подход, сравнение альтернатив',
    ],
  ),
  Competency(
    id: 'communication',
    name: 'Коммуникация',
    weight: 1.0,
    descriptions: [
      'Речь неуверенная, на вопросы не отвечает',
      'Речь сбивчивая, ответы с подсказками',
      'Чёткая речь, ответы на большинство вопросов',
      'Уверенная презентация, хорошие ответы',
      'Сильный визуальный стиль, тайминг, работа с возражениями',
    ],
  ),
  Competency(
    id: 'independence',
    name: 'Самостоятельность',
    weight: 0.75,
    descriptions: [],
  ),
  Competency(
    id: 'perspectives',
    name: 'Перспективы',
    weight: 0.75,
    descriptions: [
      'Не видит зон роста, планов нет',
      'Есть общие идеи, но нет плана',
      'Есть идеи развития и примерный план',
      'Есть roadmap, понимание рынка',
      'Готовый план внедрения, есть заинтересованные стороны',
    ],
  ),
];

const List<String> individualIndependenceDescriptions = [
  'Всё сделано по шаблону или инструкции наставника',
  'Освоена одна область, остальное поверхностно',
  'Освоены две смежные области, например код и дизайн',
  'Освоены три и более области на хорошем уровне',
  'Full-stack: исследование, код, дизайн, презентация',
];

const List<String> teamIndependenceDescriptions = [
  'Роли не распределены, хаос в работе',
  'Неравномерный вклад, один участник делает почти всё',
  'Роли распределены, но координация слабая',
  'Чёткие роли, слаженная командная работа',
  'Взаимозаменяемость, менторинг, лидерство',
];

const List<Grade> grades = [
  Grade(min: 0, max: 7, label: 'Начинающий', tone: GradeTone.beginner),
  Grade(min: 8, max: 13, label: 'Базовый', tone: GradeTone.basic),
  Grade(min: 14, max: 19, label: 'Продвинутый', tone: GradeTone.advanced),
  Grade(min: 20, max: 26, label: 'Экспертный', tone: GradeTone.expert),
];

/// Максимальный балл: вес любого профиля-квантума в сумме даёт 6.5,
/// поэтому максимум всегда 26.0.
double get maxWeightedScore => competencies.fold<double>(
  0,
  (sum, competency) => sum + maxRawScore * competency.weight,
);

List<String> descriptionsFor(Competency competency, ProjectType type) {
  if (competency.id == 'independence') {
    return type == ProjectType.team
        ? teamIndependenceDescriptions
        : individualIndependenceDescriptions;
  }
  return competency.descriptions;
}

/// «KvantoScore» — взвешенная сумма 6 компетенций по профилю квантума.
double calculateTotalScore(
  Map<String, int> scores, {
  Kvantum kvantum = Kvantum.universal,
}) {
  return competencies.fold<double>(
    0,
    (sum, competency) =>
        sum + (scores[competency.id] ?? 0) * competency.weightFor(kvantum),
  );
}

Grade gradeFor(double total) {
  for (final grade in grades.reversed) {
    if (total >= grade.min) return grade;
  }
  return grades.first;
}

Map<String, int> emptyScores() {
  return {for (final competency in competencies) competency.id: 0};
}

/// Возвращает вес компетенции в профиле квантума (для отображения и экспорта).
double weightForKvantum(String competencyId, Kvantum kvantum) {
  for (final competency in competencies) {
    if (competency.id == competencyId) return competency.weightFor(kvantum);
  }
  return 0;
}

class ProjectEvaluation {
  ProjectEvaluation({
    required this.id,
    required this.title,
    required this.leader,
    required this.authors,
    required this.type,
    required this.teamCount,
    required this.scores,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
    this.kvantum = Kvantum.universal,
  });

  final String id;
  final String title;
  final String leader;
  final String authors;
  final ProjectType type;
  final int teamCount;
  final Map<String, int> scores;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Kvantum kvantum;

  /// Кэшируем итог и уровень на время жизни неизменяемого объекта.
  late final double totalScore = calculateTotalScore(scores, kvantum: kvantum);
  late final Grade grade = gradeFor(totalScore);
  bool get isEvaluated => totalScore > 0;

  ProjectEvaluation copyWith({
    String? id,
    String? title,
    String? leader,
    String? authors,
    ProjectType? type,
    int? teamCount,
    Map<String, int>? scores,
    String? comment,
    DateTime? createdAt,
    DateTime? updatedAt,
    Kvantum? kvantum,
  }) {
    return ProjectEvaluation(
      id: id ?? this.id,
      title: title ?? this.title,
      leader: leader ?? this.leader,
      authors: authors ?? this.authors,
      type: type ?? this.type,
      teamCount: teamCount ?? this.teamCount,
      scores: scores ?? Map<String, int>.from(this.scores),
      comment: comment ?? this.comment,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      kvantum: kvantum ?? this.kvantum,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'leader': leader,
      'authors': authors,
      'type': type.name,
      'teamCount': teamCount,
      'kvantum': kvantum.id,
      'scores': scores,
      'totalScore': totalScore,
      'grade': grade.label,
      'comment': comment,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ProjectEvaluation.fromJson(Map<String, dynamic> json) {
    final rawScores = json['scores'];
    final scores = emptyScores();
    if (rawScores is Map) {
      for (final competency in competencies) {
        final value = rawScores[competency.id];
        scores[competency.id] = switch (value) {
          int score => score.clamp(0, maxRawScore),
          num score => score.round().clamp(0, maxRawScore),
          _ => 0,
        };
      }
    } else if (json['criteria'] is Map) {
      scores.addAll(_migrateOldCriteria(json['criteria'] as Map));
    }

    final type = ProjectType.fromJson(json['type'] as String?);
    final now = DateTime.now();
    return ProjectEvaluation(
      id: (json['id'] as String?) ?? _fallbackId(),
      title: (json['title'] as String?)?.trim() ?? '',
      leader: (json['leader'] as String?)?.trim() ?? '',
      authors: (json['authors'] as String?)?.trim() ?? '',
      type: type,
      teamCount: math.max(1, (json['teamCount'] as num?)?.round() ?? 1),
      scores: scores,
      comment: (json['comment'] as String?)?.trim() ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? now,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? now,
      kvantum: Kvantum.fromId(json['kvantum'] as String?),
    );
  }

  static Map<String, int> _migrateOldCriteria(Map criteria) {
    int oldToNew(dynamic value) {
      final score = value is num ? value.round() : 0;
      return switch (score) {
        1 => 1,
        2 => 2,
        3 => 4,
        _ => 0,
      };
    }

    final research = oldToNew(criteria['criterion1']);
    final communication = oldToNew(criteria['criterion2']);
    final tech = oldToNew(criteria['criterion3']);
    final presentation = oldToNew(criteria['criterion4']);
    final perspectives = oldToNew(criteria['criterion5']);

    return {
      'product': ((tech + research) / 2).round(),
      'tech': tech,
      'research': research,
      'communication': ((communication + presentation) / 2).round(),
      'independence': 2,
      'perspectives': perspectives,
    };
  }

  static String _fallbackId() =>
      DateTime.now().microsecondsSinceEpoch.toString();
}
