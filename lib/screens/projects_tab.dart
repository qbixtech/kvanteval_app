import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/evaluation.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/app_ui.dart';
import '../widgets/kvantum_logo.dart';
import '../widgets/kvantum_picker.dart';
import '../widgets/project_card.dart';

/// Вкладка «Проекты»: профиль эксперта с выбором квантума, статистика
/// и ленивая сетка карточек проектов.
class ProjectsTab extends StatelessWidget {
  const ProjectsTab({
    super.key,
    required this.state,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final AppState state;
  final VoidCallback onAdd;
  final ValueChanged<ProjectEvaluation> onEdit;
  final ValueChanged<ProjectEvaluation> onDelete;

  Future<void> _pickKvantum(BuildContext context) async {
    final picked = await showKvantumPicker(context, current: state.kvantum);
    if (picked != null) state.setKvantum(picked);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final projects = state.projects;
    final compactCards = state.settings.compactCards;
    final gutter = compact ? 16.0 : 24.0;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(gutter, 6, gutter, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ExpertHeroCard(
                  state: state,
                  onPickKvantum: () => _pickKvantum(context),
                ),
                const SizedBox(height: 14),
                _StatsRow(state: state, compact: compact),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      'Проекты',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(width: 8),
                    AppTag('${projects.length}', color: p.accentInk),
                    const Spacer(),
                    AppPillButton(
                      label: 'Добавить',
                      icon: Icons.add_rounded,
                      compact: true,
                      onTap: onAdd,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (projects.isEmpty)
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 28),
            sliver: SliverToBoxAdapter(child: _EmptyProjects(onAdd: onAdd)),
          )
        else
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 28),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 430,
                mainAxisExtent: compactCards ? 196 : 232,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final project = projects[index];
                return ProjectCard(
                  key: ValueKey(project.id),
                  project: project,
                  compact: compactCards,
                  onEdit: () => onEdit(project),
                  onDelete: () => onDelete(project),
                );
              }, childCount: projects.length),
            ),
          ),
      ],
    );
  }
}

class _ExpertHeroCard extends StatefulWidget {
  const _ExpertHeroCard({required this.state, required this.onPickKvantum});

  final AppState state;
  final VoidCallback onPickKvantum;

  @override
  State<_ExpertHeroCard> createState() => _ExpertHeroCardState();
}

class _ExpertHeroCardState extends State<_ExpertHeroCard> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.state.expertName);
    widget.state.addListener(_syncFromState);
  }

  @override
  void dispose() {
    widget.state.removeListener(_syncFromState);
    _nameController.dispose();
    super.dispose();
  }

  void _syncFromState() {
    final name = widget.state.expertName;
    if (_nameController.text.trim() != name) {
      _nameController.text = name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final compact = MediaQuery.sizeOf(context).width < 600;
    final k = widget.state.kvantum;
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
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -36,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 46,
            bottom: -56,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(compact ? 16 : 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ПРОФИЛЬ ЭКСПЕРТА',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: heroText.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '1 · Квантум',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: heroText.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 6),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: widget.onPickKvantum,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                      ),
                      child: Row(
                        children: [
                          KvantumLogo(kvantum: k, size: 34, solid: true),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              k.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: heroText,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.expand_more_rounded,
                            color: heroText.withValues(alpha: 0.8),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '2 · Эксперт',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: heroText.withValues(alpha: 0.78),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _nameController,
                  onChanged: widget.state.setExpertName,
                  style: TextStyle(
                    color: heroText,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                  cursorColor: heroText,
                  decoration: InputDecoration(
                    hintText: 'Имя эксперта',
                    hintStyle: TextStyle(
                      color: heroText.withValues(alpha: 0.55),
                    ),
                    prefixIcon: Icon(
                      Icons.person_outline_rounded,
                      color: heroText.withValues(alpha: 0.7),
                    ),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.12),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: Colors.white.withValues(alpha: 0.20),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: heroText, width: 1.6),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Веса компетенций подстроены под ${k.label}. '
                  'Максимум — ${maxWeightedScore.toStringAsFixed(1)} балла.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.3,
                    color: heroText.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final c in competencies)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${c.name} ×${formatWeight(c.weightFor(k))}',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: heroText.withValues(alpha: 0.86),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.state, required this.compact});

  final AppState state;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final items = <(String, String, IconData)>[
      ('Всего', '${state.projects.length}', Icons.folder_copy_outlined),
      ('Оценено', '${state.evaluatedCount}', Icons.verified_outlined),
      (
        'Средний балл',
        state.averageScore.toStringAsFixed(1),
        Icons.speed_rounded,
      ),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: AppCard(
              padding: EdgeInsets.all(compact ? 10 : 14),
              radius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: p.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(items[i].$3, size: 18, color: p.accentInk),
                  ),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      items[i].$2,
                      style: TextStyle(
                        fontSize: compact ? 20 : 24,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                        color: p.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    items[i].$1,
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
          ),
        ],
      ],
    );
  }
}

class _EmptyProjects extends StatelessWidget {
  const _EmptyProjects({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      radius: 28,
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(Icons.hexagon_outlined, size: 34, color: p.accentInk),
          ),
          const SizedBox(height: 12),
          Text(
            'Пока нет проектов',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Добавьте первый проект — появится оценка, радар и аналитика.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: p.ink2, height: 1.35),
          ),
          const SizedBox(height: 16),
          AppPillButton(
            label: 'Добавить проект',
            icon: Icons.add_rounded,
            onTap: onAdd,
          ),
        ],
      ),
    );
  }
}
