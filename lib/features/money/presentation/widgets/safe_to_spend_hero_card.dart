import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:daily_life_os/config/theme/app_colors.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/widgets/expandable_text_widget.dart';
import '../../domain/entities/transaction_entity.dart';

/// Refined Safe-to-Spend Today card featuring an animated radial safety arc,
/// crisp tabular figures, and an open hairline 2x2 spendable runway grid.
class SafeToSpendHeroCard extends StatelessWidget {
  final BudgetEntity budget;
  final double spentToday;
  final double weeklySpend;
  final VoidCallback? onEditBudget;
  final VoidCallback? onOpenSalaryPlan;

  const SafeToSpendHeroCard({
    super.key,
    required this.budget,
    this.spentToday = 0,
    this.weeklySpend = 0,
    this.onEditBudget,
    this.onOpenSalaryPlan,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final isDark = palette.isDark;

    final dailyLimit = budget.dailyAllowanceForToday(spentToday);
    final leftToday = dailyLimit - spentToday;
    final isOverDaily = dailyLimit > 0 && spentToday > dailyLimit;
    final isNearDaily =
        dailyLimit > 0 && !isOverDaily && (spentToday / dailyLimit) >= 0.8;
    final dailyProgress = dailyLimit > 0
        ? (spentToday / dailyLimit).clamp(0.0, 1.0)
        : 0.0;
    final safeRatio = (1.0 - dailyProgress).clamp(0.0, 1.0);
    final weeklyCap = dailyLimit * 7;
    final leftThisWeek = (weeklyCap - weeklySpend).clamp(0.0, double.infinity);
    final leftThisMonth = budget.remainingSpendable;

    final statusAccent = isOverDaily
        ? AppColors.error
        : isNearDaily
        ? AppColors.warning
        : AppColors.moduleMoney;

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: palette.divider),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5.5),
                  decoration: BoxDecoration(
                    color: statusAccent.withValues(alpha: isDark ? 0.20 : 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.shield_outlined,
                    color: statusAccent,
                    size: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: AppText(
                      'Safe to spend today',
                      style: text.titleSmall?.copyWith(
                        color: palette.heading,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (onOpenSalaryPlan != null) ...[
                          InkWell(
                            onTap: onOpenSalaryPlan,
                            borderRadius: AppRadius.radiusFull,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.moduleMoney.withValues(
                                  alpha: isDark ? 0.20 : 0.11,
                                ),
                                borderRadius: AppRadius.radiusFull,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_graph_rounded,
                                    size: 11,
                                    color: AppColors.moduleMoney,
                                  ),
                                  const SizedBox(width: 4),
                                  AppText(
                                    'Set Plan',
                                    style: text.labelSmall?.copyWith(
                                      color: AppColors.moduleMoney,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: palette.surfaceMuted,
                            borderRadius: AppRadius.radiusFull,
                          ),
                          child: AppText(
                            '${budget.daysRemaining}d left',
                            style: text.labelSmall?.copyWith(
                              color: palette.secondary,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (onEditBudget != null) ...[
                          const SizedBox(width: 5),
                          InkWell(
                            onTap: onEditBudget,
                            borderRadius: AppRadius.radiusFull,
                            child: Container(
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: palette.surfaceMuted,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.tune_rounded,
                                size: 13,
                                color: palette.secondary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Animated Radial Safety Ring + Headline Readout
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _SafeSpendMiniArc(
                  progress: isOverDaily ? 1.0 : safeRatio,
                  accentColor: statusAccent,
                  trackColor: palette.surfaceMuted,
                  centerText: isOverDaily
                      ? 'Over'
                      : '${(safeRatio * 100).round()}%',
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: AppText(
                          CurrencyUtils.format(
                            leftToday.clamp(0, double.infinity),
                          ),
                          maxLines: 1,
                          style: text.headlineMedium?.copyWith(
                            color: palette.heading,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.7,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        budget.monthlyBudget <= 0
                            ? 'Tap "Set Plan" to set monthly salary/budget'
                            : 'Available out of ${CurrencyUtils.format(dailyLimit)}/day cap',
                        softWrap: true,
                        style: text.labelSmall?.copyWith(
                          color: palette.caption,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: statusAccent.withValues(
                            alpha: isDark ? 0.20 : 0.11,
                          ),
                          borderRadius: AppRadius.radiusFull,
                        ),
                        child: AppText(
                          isOverDaily
                              ? 'Over by ${CurrencyUtils.format(spentToday - dailyLimit)}'
                              : '${(safeRatio * 100).round()}% safe',
                          style: text.labelSmall?.copyWith(
                            color: statusAccent,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            if (isOverDaily || isNearDaily) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      isOverDaily
                          ? Icons.warning_amber_rounded
                          : Icons.notifications_active_outlined,
                      size: 13,
                      color: statusAccent,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: ExpandableTextWidget(
                      text: isOverDaily
                          ? 'Daily budget exceeded (${CurrencyUtils.format(spentToday)} spent today). Pause non-essential spend tomorrow to rebalance.'
                          : 'Approaching daily limit (${(dailyProgress * 100).round()}% used today). Keep remaining spend light.',
                      collapsedMaxLines: 1,
                      toggleColor: statusAccent,
                      style: text.labelSmall?.copyWith(
                        color: palette.secondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: palette.divider),
            const SizedBox(height: 10),

            // Open 2x2 Spendable Runway Grid
            Row(
              children: [
                Expanded(
                  child: _buildMetricStat(
                    context,
                    'Spent Today',
                    CurrencyUtils.format(spentToday),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricStat(
                    context,
                    'Can Spend This Week',
                    CurrencyUtils.format(leftThisWeek),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(height: 1, thickness: 1, color: palette.divider),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildMetricStat(
                    context,
                    'Can Spend This Month',
                    CurrencyUtils.format(leftThisMonth),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricStat(
                    context,
                    'Fixed Monthly Bills',
                    CurrencyUtils.format(budget.fixedBills),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricStat(BuildContext context, String label, String value) {
    final palette = context.palette;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppText(
            label,
            style: text.labelSmall?.copyWith(
              color: palette.caption,
              fontSize: 10.5,
            ),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: AppText(
            value,
            style: text.labelLarge?.copyWith(
              color: palette.heading,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}

class _SafeSpendMiniArc extends StatelessWidget {
  final double progress;
  final Color accentColor;
  final Color trackColor;
  final String centerText;

  const _SafeSpendMiniArc({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
    required this.centerText,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        width: 64,
        height: 64,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          builder: (context, animVal, child) => CustomPaint(
            painter: _MiniArcPainter(
              progress: animVal,
              accentColor: accentColor,
              trackColor: trackColor,
            ),
            child: child,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: AppText(
                  centerText,
                  style: context.text.labelMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: context.palette.heading,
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

class _MiniArcPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final Color trackColor;

  const _MiniArcPainter({
    required this.progress,
    required this.accentColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 7) / 2;
    const stroke = 6.5;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);

    final glowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke + 4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, glowPaint);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [accentColor, AppColors.emeraldGlow, accentColor],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _MiniArcPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.trackColor != trackColor;
}
