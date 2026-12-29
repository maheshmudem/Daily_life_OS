import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../config/theme/theme_context.dart';
import 'app_text.dart';

/// Individual vector pillar rendered inside [AppPulseGauge].
@immutable
class PulseVectorSegment {
  final String label;
  final double progress;
  final Color color;

  const PulseVectorSegment({
    required this.label,
    required this.progress,
    required this.color,
  });
}

/// Custom 4-vector segmented arc gauge visualizing Daily Life OS balance
/// (Habits, Time & Focus, Safe Spend, and Vault/Renewals) around a tabular
/// 0–100 score. Uses [TweenAnimationBuilder] so zero background timers remain.
class AppPulseGauge extends StatelessWidget {
  final int score;
  final List<PulseVectorSegment> segments;
  final double size;
  final double strokeWidth;
  final String centerCaption;

  const AppPulseGauge({
    super.key,
    required this.score,
    required this.segments,
    this.size = 104,
    this.strokeWidth = 8.5,
    this.centerCaption = 'Pulse',
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final clampedScore = score.clamp(0, 100);

    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: 1),
        duration: const Duration(milliseconds: 460),
        curve: Curves.easeOutCubic,
        builder: (context, animFactor, _) {
          final animatedScore = (clampedScore * animFactor).round();
          return SizedBox(
            width: size,
            height: size,
            child: CustomPaint(
              painter: _PulseGaugePainter(
                segments: segments,
                animFactor: animFactor,
                trackColor: palette.surfaceSubtle.withValues(
                  alpha: palette.isDark ? 0.55 : 0.85,
                ),
                strokeWidth: strokeWidth,
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(strokeWidth + 6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(
                          '$animatedScore',
                          style: text.headlineMedium?.copyWith(
                            fontSize: size * 0.27,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            height: 1.0,
                            color: palette.heading,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 2),
                        AppText(
                          centerCaption,
                          style: text.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: palette.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PulseGaugePainter extends CustomPainter {
  final List<PulseVectorSegment> segments;
  final double animFactor;
  final Color trackColor;
  final double strokeWidth;

  const _PulseGaugePainter({
    required this.segments,
    required this.animFactor,
    required this.trackColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final count = segments.isEmpty ? 1 : segments.length;
    const gapRadians = 0.14;
    final totalAvailable = (2 * math.pi) - (gapRadians * count);
    final sweepPerSegment = totalAvailable / count;
    const startBase = -math.pi / 2 + (gapRadians / 2);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = trackColor;

    final activePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (segments.isEmpty) {
      canvas.drawArc(rect, 0, 2 * math.pi, false, trackPaint);
      return;
    }

    for (var i = 0; i < count; i++) {
      final segStart = startBase + i * (sweepPerSegment + gapRadians);
      canvas.drawArc(rect, segStart, sweepPerSegment, false, trackPaint);

      final progress = (segments[i].progress.clamp(0.0, 1.0)) * animFactor;
      if (progress > 0.01) {
        activePaint.color = segments[i].color;
        canvas.drawArc(
          rect,
          segStart,
          sweepPerSegment * progress,
          false,
          activePaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PulseGaugePainter oldDelegate) {
    return oldDelegate.animFactor != animFactor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.segments != segments;
  }
}
