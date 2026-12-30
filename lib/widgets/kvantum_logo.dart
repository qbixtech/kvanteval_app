import 'package:flutter/material.dart';

import '../models/kvantum.dart';
import '../theme/app_theme.dart';

/// Эмблема квантума: цветной squircle-бейдж с глифом направления.
class KvantumLogo extends StatelessWidget {
  const KvantumLogo({
    super.key,
    required this.kvantum,
    this.size = 40,
    this.solid = false,
  });

  final Kvantum kvantum;
  final double size;

  /// [solid] — заливка цветом квантума (для hero-карточек и тёмных фонов).
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final base = kvantum.color;
    final iconColor = solid
        ? Colors.white
        : (p.isDark ? Color.lerp(base, Colors.white, 0.28)! : base);
    final bg = solid ? base : base.withValues(alpha: p.isDark ? 0.24 : 0.14);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Icon(kvantum.icon, size: size * 0.52, color: iconColor),
    );
  }
}

/// Знак приложения: градиентная «сота» с галочкой (Q-галочка).
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [p.fabStart, p.fabEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.34),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.hexagon_rounded, size: size * 0.66, color: p.onAccent),
          Icon(Icons.check_rounded, size: size * 0.34, color: p.onAccent),
        ],
      ),
    );
  }
}
