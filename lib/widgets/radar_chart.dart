import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/evaluation.dart';

class RadarChart extends StatelessWidget {
  const RadarChart({
    super.key,
    required this.scores,
    this.size = 220,
    this.showLabels = true,
  });

  final Map<String, int> scores;
  final double size;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Радар компетенций проекта',
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _RadarPainter(
            scores: scores,
            colors: Theme.of(context).colorScheme,
            textStyle: Theme.of(context).textTheme.labelSmall,
            showLabels: showLabels,
          ),
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.scores,
    required this.colors,
    required this.textStyle,
    required this.showLabels,
  });

  final Map<String, int> scores;
  final ColorScheme colors;
  final TextStyle? textStyle;
  final bool showLabels;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final labelInset = showLabels ? 34.0 : 10.0;
    final radius = math.min(size.width, size.height) / 2 - labelInset;
    final angleStep = 2 * math.pi / competencies.length;

    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colors.outlineVariant.withValues(alpha: 0.7);

    final axisPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = colors.outlineVariant.withValues(alpha: 0.5);

    for (var level = 1; level <= maxRawScore; level++) {
      final path = Path();
      final levelRadius = radius * level / maxRawScore;
      for (var i = 0; i < competencies.length; i++) {
        final angle = angleStep * i - math.pi / 2;
        final point =
            center +
            Offset(
              math.cos(angle) * levelRadius,
              math.sin(angle) * levelRadius,
            );
        if (i == 0) {
          path.moveTo(point.dx, point.dy);
        } else {
          path.lineTo(point.dx, point.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (var i = 0; i < competencies.length; i++) {
      final angle = angleStep * i - math.pi / 2;
      final end =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      canvas.drawLine(center, end, axisPaint);
    }

    final valuePath = Path();
    final valuePoints = <Offset>[];
    for (var i = 0; i < competencies.length; i++) {
      final competency = competencies[i];
      final score = (scores[competency.id] ?? 0).clamp(0, maxRawScore);
      final angle = angleStep * i - math.pi / 2;
      final point =
          center +
          Offset(
            math.cos(angle) * radius * score / maxRawScore,
            math.sin(angle) * radius * score / maxRawScore,
          );
      valuePoints.add(point);
      if (i == 0) {
        valuePath.moveTo(point.dx, point.dy);
      } else {
        valuePath.lineTo(point.dx, point.dy);
      }
    }
    valuePath.close();

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = colors.primary.withValues(alpha: 0.24);
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeJoin = StrokeJoin.round
      ..color = colors.primary;
    canvas.drawPath(valuePath, fillPaint);
    canvas.drawPath(valuePath, strokePaint);

    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = colors.primary;
    for (final point in valuePoints) {
      canvas.drawCircle(point, 3.2, dotPaint);
    }

    if (!showLabels) return;

    for (var i = 0; i < competencies.length; i++) {
      final competency = competencies[i];
      final angle = angleStep * i - math.pi / 2;
      final labelPoint =
          center +
          Offset(
            math.cos(angle) * (radius + 25),
            math.sin(angle) * (radius + 25),
          );
      final painter = TextPainter(
        text: TextSpan(
          text: competency.name,
          style: (textStyle ?? const TextStyle()).copyWith(
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 92);

      final x = labelPoint.dx - painter.width / 2;
      final y = labelPoint.dy - painter.height / 2;
      painter.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) {
    return oldDelegate.scores != scores ||
        oldDelegate.colors != colors ||
        oldDelegate.showLabels != showLabels;
  }
}
