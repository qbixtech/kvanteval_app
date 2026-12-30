import 'dart:math' as math;

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter/material.dart';

import '../models/evaluation.dart';
import '../theme/app_theme.dart';

/// Радарная диаграмма 6 компетенций. Перерисовывается только при изменении
/// данных, палитры или флагов (см. shouldRepaint).
class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.scores,
    this.size = 220,
    this.showLabels = true,
    this.lineColor,
    this.fillColor,
    this.gridColor,
    this.labelColor,
  });

  final Map<String, int> scores;
  final double size;
  final bool showLabels;
  final Color? lineColor;
  final Color? fillColor;
  final Color? gridColor;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final line = lineColor ?? p.accent;
    final fill = fillColor ?? line.withValues(alpha: 0.20);
    final grid = gridColor ?? p.outline;
    final label = labelColor ?? p.ink2;
    return Semantics(
      label: 'Радар компетенций проекта',
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _RadarPainter(
              scores: Map<String, int>.of(scores),
              line: line,
              fill: fill,
              grid: grid,
              label: label,
              showLabels: showLabels,
            ),
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.scores,
    required this.line,
    required this.fill,
    required this.grid,
    required this.label,
    required this.showLabels,
  });

  final Map<String, int> scores;
  final Color line;
  final Color fill;
  final Color grid;
  final Color label;
  final bool showLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final labelInset = showLabels ? 32.0 : 8.0;
    final radius = math.min(size.width, size.height) / 2 - labelInset;
    if (radius <= 0) return;
    final count = competencies.length;
    final angleStep = 2 * math.pi / count;

    // Кэшируем направления осей (cos/sin) один раз на отрисовку.
    final cosines = List<double>.generate(
      count,
      (i) => math.cos(angleStep * i - math.pi / 2),
    );
    final sines = List<double>.generate(
      count,
      (i) => math.sin(angleStep * i - math.pi / 2),
    );

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = grid.withValues(alpha: 0.85);

    final axisPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = grid.withValues(alpha: 0.55);

    for (var level = 1; level <= maxRawScore; level++) {
      final path = Path();
      final levelRadius = radius * level / maxRawScore;
      for (var i = 0; i < count; i++) {
        final x = center.dx + cosines[i] * levelRadius;
        final y = center.dy + sines[i] * levelRadius;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < count; i++) {
      canvas.drawLine(
        center,
        center + Offset(cosines[i] * radius, sines[i] * radius),
        axisPaint,
      );
    }

    final valuePath = Path();
    final valuePoints = <Offset>[];
    for (var i = 0; i < count; i++) {
      final competency = competencies[i];
      final score = (scores[competency.id] ?? 0).clamp(0, maxRawScore);
      final r = radius * score / maxRawScore;
      final point = center + Offset(cosines[i] * r, sines[i] * r);
      valuePoints.add(point);
      if (i == 0) {
        valuePath.moveTo(point.dx, point.dy);
      } else {
        valuePath.lineTo(point.dx, point.dy);
      }
    }
    valuePath.close();

    canvas.drawPath(valuePath, Paint()..color = fill);
    canvas.drawPath(
      valuePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round
        ..color = line,
    );

    final dotPaint = Paint()..color = line;
    for (final point in valuePoints) {
      canvas.drawCircle(point, 3.0, dotPaint);
    }

    if (!showLabels) return;

    for (var i = 0; i < count; i++) {
      final competency = competencies[i];
      final labelPoint =
          center + Offset(cosines[i] * (radius + 24), sines[i] * (radius + 24));
      final painter = TextPainter(
        text: TextSpan(
          text: competency.name,
          style: TextStyle(
            color: label,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 92);
      painter.paint(
        canvas,
        Offset(
          labelPoint.dx - painter.width / 2,
          labelPoint.dy - painter.height / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return !mapEquals(oldDelegate.scores, scores) ||
        oldDelegate.line != line ||
        oldDelegate.fill != fill ||
        oldDelegate.grid != grid ||
        oldDelegate.label != label ||
        oldDelegate.showLabels != showLabels;
  }
}
