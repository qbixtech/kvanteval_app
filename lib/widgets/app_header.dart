import 'package:flutter/material.dart';

import '../core/format.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'kvantum_logo.dart';

/// Верхняя шапка: заголовок экрана, селектор квантума и аватар эксперта.
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.state,
    required this.compact,
    required this.onKvantumTap,
    required this.onProfileTap,
  });

  final String title;
  final String subtitle;
  final AppState state;
  final bool compact;
  final VoidCallback onKvantumTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final kvantum = state.kvantum;
    final initials = initialsOf(state.expertName);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 16 : 24,
        10,
        compact ? 16 : 24,
        10,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 20 : 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                    color: p.ink,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: p.ink2),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: onKvantumTap,
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.outline),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    KvantumLogo(kvantum: kvantum, size: 28),
                    if (!compact) ...[
                      const SizedBox(width: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 130),
                        child: Text(
                          kvantum.short,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 4),
                    Icon(Icons.expand_more_rounded, size: 18, color: p.ink2),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onProfileTap,
              child: Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: p.primaryContainer,
                  border: Border.all(color: p.accent, width: 2),
                ),
                child: initials.isEmpty
                    ? Icon(
                        Icons.person_outline_rounded,
                        size: 20,
                        color: p.primary,
                      )
                    : Text(
                        initials,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: p.primary,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
