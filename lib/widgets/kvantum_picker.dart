import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models/evaluation.dart';
import '../models/kvantum.dart';
import '../theme/app_theme.dart';
import 'app_ui.dart';
import 'kvantum_logo.dart';

/// Строка-подсказка о фокусе квантума: две самые весомые компетенции.
String kvantumFocus(Kvantum kvantum) {
  final sorted = [...competencies]
    ..sort((a, b) => b.weightFor(kvantum).compareTo(a.weightFor(kvantum)));
  final first = sorted[0];
  final second = sorted[1];
  return '${first.name} ×${formatWeight(first.weightFor(kvantum))} · '
      '${second.name} ×${formatWeight(second.weightFor(kvantum))}';
}

Future<Kvantum?> showKvantumPicker(
  BuildContext context, {
  required Kvantum current,
}) {
  return showModalBottomSheet<Kvantum>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _KvantumPickerSheet(current: current),
  );
}

class _KvantumPickerSheet extends StatelessWidget {
  const _KvantumPickerSheet({required this.current});

  final Kvantum current;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final height = MediaQuery.sizeOf(context).height * 0.86;
    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: p.outline),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.outlineStrong,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Квантум эксперта',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: p.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'От направления зависят веса компетенций',
                              style: TextStyle(fontSize: 12.5, color: p.ink2),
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
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                    itemCount: Kvantum.values.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final k = Kvantum.values[index];
                      final selected = k == current;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.of(context).pop(k),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? p.accent.withValues(
                                      alpha: p.isDark ? 0.16 : 0.10,
                                    )
                                  : p.surface2,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected ? p.accent : p.outline,
                                width: selected ? 1.6 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                KvantumLogo(kvantum: k, size: 44),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        k.label,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: p.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        k.tagline,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: p.ink2,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Фокус: ${kvantumFocus(k)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: p.accentInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  selected
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  size: 22,
                                  color: selected ? p.accent : p.outlineStrong,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
