import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_decorations.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../domain/entities/planner_item_entity.dart';
import 'planner_week_strip.dart';

/// Theme-adaptive Planner Overview & 7-Day Horizon Card.
///
/// Built strictly on Daily Life OS design tokens (`context.palette`,
/// [AppColors.moduleTime] Sunrise Amber, [AppSpacing], [AppRadius], and
/// `AppText`) with content-proportional sizing:
/// - Left completion ring + concise status summary + optional 1-tap `Up Next`
///   focus pill (collapsed when no pending item exists)
/// - Surface-muted 4-metric interactive filter strip (`Active`, `Today`,
///   `Overdue`, `Done`)
/// - Seamless hairline-divided [PlannerWeekStrip]
class PlannerHeroCard extends StatelessWidget {
  final int totalCount;
  final int todayCount;
  final int overdueCount;
  final int completedCount;
  final String todayIso;
  final String? selectedDateIso;
  final String targetDateLabel;
  final int weekOffset;
  final List<PlannerItemEntity> allItems;
  final PlannerItemEntity? nextPendingItem;
  final bool isActiveMetricSelected;
  final bool isTodayMetricSelected;
  final bool isOverdueMetricSelected;
  final bool isDoneMetricSelected;
  final VoidCallback onTapActiveMetric;
  final VoidCallback onTapTodayMetric;
  final VoidCallback onTapOverdueMetric;
  final VoidCallback onTapDoneMetric;
  final ValueChanged<String?> onSelectDate;
  final ValueChanged<int> onChangeWeekOffset;
  final ValueChanged<PlannerItemEntity>? onFocusNext;
  final VoidCallback? onAutoPlan;

  const PlannerHeroCard({
    super.key,
    required this.totalCount,
    required this.todayCount,
    required this.overdueCount,
    required this.completedCount,
    required this.todayIso,
    required this.selectedDateIso,
    required this.targetDateLabel,
    required this.weekOffset,
    required this.allItems,
    this.nextPendingItem,
    required this.isActiveMetricSelected,
    required this.isTodayMetricSelected,
    required this.isOverdueMetricSelected,
    required this.isDoneMetricSelected,
    required this.onTapActiveMetric,
    required this.onTapTodayMetric,
    required this.onTapOverdueMetric,
    required this.onTapDoneMetric,
    required this.onSelectDate,
    required this.onChangeWeekOffset,
    this.onFocusNext,
    this.onAutoPlan,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = context.text;
    final isDark = palette.isDark;

    final pendingCount = math.max(0, totalCount - completedCount);
    final progress = totalCount > 0
        ? (completedCount / totalCount).clamp(0.0, 1.0)
        : 0.0;
    final completionPct = (progress * 100).round();

    final amberAccent = isDark
        ? AppColors.moduleTimeLight
        : AppColors.moduleTimeDark;

    final String headline;
    final String subtitle;
    if (totalCount == 0) {
      headline = 'No reminders scheduled yet';
      subtitle = 'Add a reminder or pick a quick template below';
    } else if (pendingCount == 0) {
      headline = 'All $totalCount reminders completed';
      subtitle = 'Schedule clear for today';
    } else if (overdueCount > 0) {
      headline =
          '$pendingCount active, $overdueCount overdue ${overdueCount == 1 ? 'task' : 'tasks'}';
      subtitle = '$completedCount of $totalCount completed so far';
    } else {
      headline =
          '$pendingCount active ${pendingCount == 1 ? 'reminder' : 'reminders'}';
      subtitle = '$completedCount of $totalCount completed ($completionPct%)';
    }

    return Container(
      decoration: AppDecorations.card(context),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          12,
          AppSpacing.md,
          10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── 1. Compact Ring + Concise Summary + Inline Up-Next Pill ─────
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _PlannerCompletionRing(
                  progress: progress,
                  percentage: completionPct,
                  isDark: isDark,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        selectedDateIso == null ? headline : targetDateLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.25,
                          color: palette.heading,
                        ),
                      ),
                      const SizedBox(height: 1),
                      AppText(
                        selectedDateIso == null ? subtitle : headline,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                          color: palette.caption,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (onAutoPlan != null ||
                (nextPendingItem != null && onFocusNext != null)) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (onAutoPlan != null)
                    Material(
                      color: AppColors.primary.withValues(
                        alpha: isDark ? 0.20 : 0.10,
                      ),
                      borderRadius: AppRadius.radiusFull,
                      child: InkWell(
                        key: const ValueKey('planner_auto_plan_btn'),
                        borderRadius: AppRadius.radiusFull,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onAutoPlan!();
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.auto_fix_high_rounded,
                                size: 12.5,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 4),
                              AppText.labelSmall(
                                'Auto-Plan',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (nextPendingItem != null && onFocusNext != null)
                    Material(
                      color: AppColors.moduleTime.withValues(
                        alpha: isDark ? 0.18 : 0.11,
                      ),
                      borderRadius: AppRadius.radiusFull,
                      child: InkWell(
                        borderRadius: AppRadius.radiusFull,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          onFocusNext!(nextPendingItem!);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 13,
                                color: AppColors.moduleTime,
                              ),
                              const SizedBox(width: 4),
                              AppText.labelSmall(
                                'Focus',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: amberAccent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],

            const SizedBox(height: 10),

            // ── 2. Open hairline-divided 4-Metric Interactive Strip ─────────
            Divider(height: 1, thickness: 1, color: palette.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: _HeroMetricTile(
                      key: const ValueKey('planner_metric_active'),
                      icon: Icons.pending_actions_rounded,
                      accentColor: AppColors.primary,
                      label: 'Active',
                      value: '$pendingCount',
                      isActive: isActiveMetricSelected,
                      onTap: onTapActiveMetric,
                    ),
                  ),
                  _metricDivider(palette.divider),
                  Expanded(
                    child: _HeroMetricTile(
                      key: const ValueKey('planner_metric_today'),
                      icon: Icons.today_rounded,
                      accentColor: AppColors.moduleTime,
                      label: 'Today',
                      value: '$todayCount',
                      isActive: isTodayMetricSelected,
                      onTap: onTapTodayMetric,
                    ),
                  ),
                  _metricDivider(palette.divider),
                  Expanded(
                    child: _HeroMetricTile(
                      key: const ValueKey('planner_metric_overdue'),
                      icon: Icons.warning_amber_rounded,
                      accentColor: overdueCount > 0
                          ? AppColors.error
                          : palette.caption,
                      label: 'Overdue',
                      value: '$overdueCount',
                      highlightError: overdueCount > 0,
                      isActive: isOverdueMetricSelected,
                      onTap: onTapOverdueMetric,
                    ),
                  ),
                  _metricDivider(palette.divider),
                  Expanded(
                    child: _HeroMetricTile(
                      key: const ValueKey('planner_metric_done'),
                      icon: Icons.check_circle_outline_rounded,
                      accentColor: AppColors.success,
                      label: 'Done',
                      value: '$completionPct%',
                      isActive: isDoneMetricSelected,
                      onTap: onTapDoneMetric,
                    ),
                  ),
                ],
              ),
            ),

            Divider(height: 1, thickness: 1, color: palette.divider),
            const SizedBox(height: 8),

            // ── 3. Embedded 7-Day Week Horizon ──────────────────────────────
            PlannerWeekStrip(
              selectedDateIso: selectedDateIso,
              weekOffset: weekOffset,
              allItems: allItems,
              embeddedInHero: true,
              onSelectDate: onSelectDate,
              onChangeWeekOffset: onChangeWeekOffset,
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricDivider(Color color) =>
      Container(width: 1, height: 24, color: color);
}

class _PlannerCompletionRing extends StatelessWidget {
  final double progress;
  final int percentage;
  final bool isDark;

  const _PlannerCompletionRing({
    required this.progress,
    required this.percentage,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = context.text;
    final ringColor = percentage >= 100
        ? AppColors.success
        : AppColors.moduleTime;

    return RepaintBoundary(
      child: SizedBox(
        width: 40,
        height: 40,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, child) {
            return CustomPaint(
              painter: _RingPainter(
                progress: animatedValue,
                color: ringColor,
                trackColor: palette.surfaceSubtle,
              ),
              child: child,
            );
          },
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: AppText(
                  '$percentage%',
                  style: textTheme.labelMedium?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: palette.heading,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  const _RingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 3.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0.005) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final sweep = 2 * math.pi * progress;

      // Zero-blur layered halo (avoids costly per-frame MaskFilter.blur passes)
      final outerHaloPaint = Paint()
        ..color = color.withValues(alpha: 0.14)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, outerHaloPaint);

      final innerHaloPaint = Paint()
        ..color = color.withValues(alpha: 0.24)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.8
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, innerHaloPaint);

      final arcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}

class _HeroMetricTile extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String label;
  final String value;
  final bool highlightError;
  final bool isActive;
  final VoidCallback onTap;

  const _HeroMetricTile({
    super.key,
    required this.icon,
    required this.accentColor,
    required this.label,
    required this.value,
    this.highlightError = false,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = context.text;

    return InkWell(
      borderRadius: BorderRadius.circular(9),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4.5),
        decoration: BoxDecoration(
          color: isActive ? palette.card : AppColors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: isActive
                ? accentColor.withValues(alpha: palette.isDark ? 0.45 : 0.35)
                : AppColors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: AppText(
                value,
                maxLines: 1,
                style: textTheme.titleSmall?.copyWith(
                  fontSize: 15.5,
                  height: 1.15,
                  letterSpacing: -0.3,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: highlightError
                      ? AppColors.error
                      : (isActive ? accentColor : palette.heading),
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 11.5, color: accentColor),
                  const SizedBox(width: 3.5),
                  AppText(
                    label,
                    maxLines: 1,
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 10.5,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                      color: isActive ? accentColor : palette.caption,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
