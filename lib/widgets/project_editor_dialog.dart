import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/evaluation.dart';
import '../models/kvantum.dart';
import '../theme/app_theme.dart';
import 'app_ui.dart';
import 'kvantum_logo.dart';
import 'radar_chart.dart';

/// Диалог создания/редактирования проекта.
///
/// Показывает веса компетенций текущего квантума и живой предпросмотр
/// итогового балла и радара.
class ProjectEditorDialog extends StatefulWidget {
  const ProjectEditorDialog({super.key, this.project, required this.kvantum});

  final ProjectEvaluation? project;
  final Kvantum kvantum;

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

  Kvantum get _kvantum => widget.project?.kvantum ?? widget.kvantum;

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
        kvantum: _kvantum,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final media = MediaQuery.of(context);
    final compact = media.size.width < 600;
    final total = calculateTotalScore(_scores, kvantum: _kvantum);
    final grade = gradeFor(total);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 28,
        vertical: compact ? 12 : 24,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: media.size.height - (compact ? 24 : 48),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: p.outline),
            boxShadow: p.isDark
                ? null
                : const [
                    BoxShadow(
                      color: Color(0x33061E16),
                      blurRadius: 40,
                      offset: Offset(0, 16),
                    ),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 12, 12),
                child: Row(
                  children: [
                    KvantumLogo(kvantum: _kvantum, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _kvantum.label.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: p.accentInk,
                            ),
                          ),
                          Text(
                            widget.project == null
                                ? 'Оценка проекта'
                                : 'Редактирование проекта',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: p.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AppIconButton(
                      icon: Icons.close_rounded,
                      onTap: () => Navigator.of(context).pop(),
                      tooltip: 'Закрыть',
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.outline),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 20,
                    14,
                    compact ? 14 : 20,
                    12,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: _titleController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Название проекта',
                            prefixIcon: Icon(Icons.title_rounded),
                          ),
                          validator: _required,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _leaderController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Руководитель',
                            prefixIcon: Icon(Icons.supervisor_account_outlined),
                          ),
                          validator: _required,
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _authorsController,
                          minLines: 1,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Авторы',
                            prefixIcon: Icon(Icons.groups_outlined),
                          ),
                          validator: _required,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _ChoicePill(
                              label: 'Индивидуальный',
                              icon: Icons.person_outline_rounded,
                              selected: _type == ProjectType.individual,
                              onTap: () => setState(
                                () => _type = ProjectType.individual,
                              ),
                            ),
                            _ChoicePill(
                              label: 'Командный',
                              icon: Icons.groups_outlined,
                              selected: _type == ProjectType.team,
                              onTap: () =>
                                  setState(() => _type = ProjectType.team),
                            ),
                            if (_type == ProjectType.team)
                              SizedBox(
                                width: 136,
                                child: DropdownButtonFormField<int>(
                                  initialValue: _teamCount,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: 'Участников',
                                    isDense: true,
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
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Text(
                              'Компетенции',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: p.ink,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              'KvantoScore · ${_kvantum.label}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: p.accentInk,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        for (final competency in competencies)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ScoreCard(
                              competency: competency,
                              type: _type,
                              value: _scores[competency.id] ?? 0,
                              weight: competency.weightFor(_kvantum),
                              onChanged: (value) => setState(
                                () => _scores = {
                                  ..._scores,
                                  competency.id: value,
                                },
                              ),
                            ),
                          ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _commentController,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Комментарий эксперта',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        _TotalPreview(
                          total: total,
                          grade: grade,
                          scores: _scores,
                          kvantum: _kvantum,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.outline)),
                ),
                child: Row(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => Navigator.of(context).pop(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          child: Text(
                            'Отмена',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: p.ink2,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    AppPillButton(
                      label: 'Сохранить',
                      icon: Icons.check_rounded,
                      onTap: _save,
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

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? p.accent : p.surface2,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? p.accent : p.outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: selected ? p.onAccent : p.ink2),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? p.onAccent : p.ink2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.competency,
    required this.type,
    required this.value,
    required this.weight,
    required this.onChanged,
  });

  final Competency competency;
  final ProjectType type;
  final int value;
  final double weight;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final descriptions = descriptionsFor(competency, type);
    final description = value < descriptions.length ? descriptions[value] : '';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  competency.name,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: p.ink,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: p.accent.withValues(alpha: p.isDark ? 0.20 : 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '×${formatWeight(weight)}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: p.accentInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var score = 0; score <= maxRawScore; score++) ...[
                if (score > 0) const SizedBox(width: 6),
                Expanded(
                  child: _ScoreSegment(
                    label: '$score',
                    score: score,
                    selected: value == score,
                    onTap: () => onChanged(score),
                  ),
                ),
              ],
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(fontSize: 11.5, height: 1.3, color: p.ink2),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScoreSegment extends StatelessWidget {
  const _ScoreSegment({
    required this.label,
    required this.score,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int score;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = score == 4 ? p.accent : scoreSegmentColor(score, p);
    Color textColor;
    if (!selected) {
      textColor = p.ink;
    } else if (score == 4) {
      textColor = p.onAccent;
    } else if (score == 2 || score == 3) {
      textColor = const Color(0xFF0F2A22);
    } else if (score == 0) {
      textColor = p.surface;
    } else {
      textColor = Colors.white;
    }
    return Semantics(
      button: true,
      selected: selected,
      label: 'Оценка $score из $maxRawScore',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? color : p.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? color : p.outline,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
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
    required this.kvantum,
  });

  final double total;
  final Grade grade;
  final Map<String, int> scores;
  final Kvantum kvantum;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final heroText = p.heroText;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.heroStart, p.heroMid, p.heroEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: appHeroShadow(p),
      ),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;
          final info = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ИТОГО · ${kvantum.label.toUpperCase()}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: heroText.withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    total.toStringAsFixed(1),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      color: heroText,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '/ ${maxWeightedScore.toStringAsFixed(1)}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: heroText.withValues(alpha: 0.72),
                    ),
                  ),
                ],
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
                  grade.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: heroText,
                  ),
                ),
              ),
            ],
          );
          final radar = RadarChart(
            scores: scores,
            size: compact ? 120 : 150,
            showLabels: false,
            lineColor: heroText,
            fillColor: heroText.withValues(alpha: 0.16),
            gridColor: heroText.withValues(alpha: 0.25),
          );
          if (compact) {
            return Column(children: [info, const SizedBox(height: 8), radar]);
          }
          return Row(
            children: [
              Expanded(child: info),
              const SizedBox(width: 8),
              radar,
            ],
          );
        },
      ),
    );
  }
}
