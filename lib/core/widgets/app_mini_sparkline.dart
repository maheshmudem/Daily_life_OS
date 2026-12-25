import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../config/theme/app_colors.dart';

/// Compact 7-point smooth trend sparkline used inside Bento cards and habit/spend
/// rows to encode recent momentum at a glance.
class AppMiniSparkline extends StatelessWidget {
  final List<double> values;
  final Color color;
  final double width;
  final double height;
  final double strokeWidth;
  final bool showEndDot;

  const AppMiniSparkline({
    super.key,
    required this.values,
    this.color = AppColors.primary,
    this.width = 56,
    this.height = 20,
    this.strokeWidth = 1.8,
    this.showEndDot = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _MiniSparklinePainter(
          values: values,
          color: color,
          strokeWidth: strokeWidth,
          showEndDot: showEndDot,
        ),
      ),
    );
  }
}

class _MiniSparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double strokeWidth;
  final bool showEndDot;

  const _MiniSparklinePainter({
    required this.values,
    required this.color,
    required this.strokeWidth,
    required this.showEndDot,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty || size.width <= 0 || size.height <= 0) return;

    final safeValues = values.length == 1
        ? [values.first, values.first]
        : values;
    final minVal = safeValues.reduce(math.min);
    final maxVal = safeValues.reduce(math.max);
    final span = (maxVal - minVal).abs() < 0.0001 ? 1.0 : (maxVal - minVal);
    final verticalPad = strokeWidth + 2.0;
    final usableHeight = math.max(1.0, size.height - verticalPad * 2);
    final stepX = size.width / (safeValues.length - 1);

    final points = <Offset>[];
    for (var i = 0; i < safeValues.length; i++) {
      final norm = ((safeValues[i] - minVal) / span).clamp(0.0, 1.0);
      final x = i * stepX;
      final y = size.height - verticalPad - (norm * usableHeight);
      points.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      linePath.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }

    final fillPath = Path.from(linePath)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withValues(alpha: 0.24), color.withValues(alpha: 0.0)],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fillPath, fillPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawPath(linePath, strokePaint);

    if (showEndDot) {
      final dotPaint = Paint()..color = color;
      canvas.drawCircle(points.last, strokeWidth + 0.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MiniSparklinePainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.showEndDot != showEndDot;
  }
}
