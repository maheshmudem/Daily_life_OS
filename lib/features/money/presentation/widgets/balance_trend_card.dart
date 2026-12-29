import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../domain/entities/money_insights.dart';

/// Flagship Revolut-Metal / Apple-Card Wealth Hero + Open Crosshair Cashflow Grid:
/// 1. Brushed Midnight-Emerald Obsidian Metallic Card with ambient aurora glow,
///    glass status pills, animated count-up tabular balance, luminous 14-day
///    interactive sparkline, and 5 frosted-glass circular quick actions.
/// 2. Calm porcelain/obsidian 2x2 open hairline crosshair grid underneath for
///    high-legibility monthly cashflow figures.
class BalanceTrendCard extends StatefulWidget {
  final MoneyInsights insights;
  final VoidCallback onAddExpense;
  final VoidCallback onAddIncome;
  final VoidCallback onOpenInsights;
  final VoidCallback? onOpenAiSimulator;
  final VoidCallback? onOpenIou;

  const BalanceTrendCard({
    super.key,
    required this.insights,
    required this.onAddExpense,
    required this.onAddIncome,
    required this.onOpenInsights,
    this.onOpenAiSimulator,
    this.onOpenIou,
  });

  @override
  State<BalanceTrendCard> createState() => _BalanceTrendCardState();
}

class _BalanceTrendCardState extends State<BalanceTrendCard> {
  bool _hideBalance = false;
  int? _touchedDayIndex;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final insights = widget.insights;
    final isPositive = insights.balanceChange >= 0;
    final changeColor = isPositive
        ? AppColors.emeraldGlow
        : AppColors.errorLight;

    final points = insights.balanceTrend;
    final activeBalance =
        (_touchedDayIndex != null &&
            _touchedDayIndex! >= 0 &&
            _touchedDayIndex! < points.length)
        ? points[_touchedDayIndex!]
        : insights.balance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── 1. Signature Obsidian-Emerald Metallic Wealth Card ──────────────
        AppPremiumHeroCard.emerald(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
          child: Column(
            children: [
              // Top Row: Glass Main Account Pill + Net Worth Pill + Eye Toggle
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4.5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.textWhite.withValues(alpha: 0.10),
                      borderRadius: AppRadius.radiusFull,
                      border: Border.all(
                        color: AppColors.textWhite.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: changeColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: changeColor.withValues(alpha: 0.7),
                                blurRadius: 6,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        AppText(
                          StringConstants.mainAccount,
                          style: text.labelSmall?.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textWhite.withValues(alpha: 0.90),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  if (insights.totalAssets > 0) ...[
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldGlow.withValues(alpha: 0.16),
                          borderRadius: AppRadius.radiusFull,
                          border: Border.all(
                            color: AppColors.emeraldGlow.withValues(
                              alpha: 0.28,
                            ),
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: AppText(
                            _hideBalance
                                ? 'Net Worth ••••'
                                : 'Net Worth ${CurrencyUtils.compact(insights.netWorth)}',
                            style: text.labelSmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.emeraldGlow,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Tooltip(
                    message: _hideBalance ? 'Show balance' : 'Hide balance',
                    child: InkWell(
                      key: const ValueKey('toggle_balance_privacy'),
                      borderRadius: AppRadius.radiusFull,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _hideBalance = !_hideBalance);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6.5),
                        decoration: BoxDecoration(
                          color: AppColors.textWhite.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.textWhite.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Icon(
                          _hideBalance
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 14,
                          color: AppColors.textWhite.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Total Balance Label + Scrubbing Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(
                    StringConstants.totalBalance,
                    style: text.labelSmall?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.4,
                      color: AppColors.white70,
                    ),
                  ),
                  if (_touchedDayIndex != null && points.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldGlow.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: AppText(
                        'Day ${_touchedDayIndex! + 1}/${points.length}',
                        style: text.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emeraldGlow,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),

              // Smooth Animated Rolling Balance Display
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _hideBalance
                    ? AppText(
                        '${CurrencyUtils.symbol} ••••••',
                        key: const ValueKey('masked_balance'),
                        style: text.headlineLarge?.copyWith(
                          fontSize: 33,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.textWhite,
                        ),
                      )
                    : TweenAnimationBuilder<double>(
                        key: const ValueKey('visible_balance_animated'),
                        tween: Tween<double>(
                          begin: activeBalance,
                          end: activeBalance,
                        ),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, animVal, _) {
                          final formatted = CurrencyUtils.format(
                            animVal,
                            decimals: 2,
                          );
                          final dotIndex = formatted.lastIndexOf('.');
                          final wholePart = dotIndex != -1
                              ? formatted.substring(0, dotIndex)
                              : formatted;
                          final decimalPart = dotIndex != -1
                              ? formatted.substring(dotIndex)
                              : '.00';

                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AppText.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: wholePart,
                                    style: text.headlineLarge?.copyWith(
                                      fontSize: 36,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textWhite,
                                      letterSpacing: -1.1,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  TextSpan(
                                    text: decimalPart,
                                    style: text.titleMedium?.copyWith(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.white60,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 6),

              // 14-Day Delta Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isPositive
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    color: changeColor,
                    size: 14,
                  ),
                  const SizedBox(width: 4),
                  AppText.captionBold(
                    _hideBalance
                        ? '••••'
                        : CurrencyUtils.signed(
                            insights.balanceChange,
                            isCredit: isPositive,
                            decimals: 2,
                          ),
                    color: changeColor,
                    fontSize: 12,
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: changeColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: AppText.captionBold(
                      '${isPositive ? '▲' : '▼'} ${insights.balanceChangePercent.abs().toStringAsFixed(1)}% (14d)',
                      color: changeColor,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Glowing 14-day interactive LineChart
              SizedBox(
                height: 82,
                child: _BalanceLineChart(
                  points: insights.balanceTrend,
                  onTouchIndexChanged: (idx) {
                    if (_touchedDayIndex != idx) {
                      setState(() => _touchedDayIndex = idx);
                    }
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 5 Revolut-Metal Frosted Glass Quick-Action Tiles
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _DockActionTile(
                      icon: Icons.add_rounded,
                      label: StringConstants.moneyNavAdd,
                      accentColor: AppColors.moduleMoney,
                      isFilled: true,
                      onTap: widget.onAddExpense,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _DockActionTile(
                      icon: Icons.south_west_rounded,
                      label: 'Income',
                      accentColor: AppColors.emeraldGlow,
                      isFilled: false,
                      onTap: widget.onAddIncome,
                    ),
                  ),
                  if (widget.onOpenIou != null) ...[
                    const SizedBox(width: 6),
                    Expanded(
                      child: _DockActionTile(
                        icon: Icons.swap_horiz_rounded,
                        label: 'Lend / Borrow',
                        accentColor: AppColors.moduleTimeLight,
                        isFilled: false,
                        onTap: widget.onOpenIou!,
                      ),
                    ),
                  ],
                  if (widget.onOpenAiSimulator != null) ...[
                    const SizedBox(width: 6),
                    Expanded(
                      child: _DockActionTile(
                        icon: Icons.auto_awesome_rounded,
                        label: 'AI Check',
                        accentColor: AppColors.primaryLight,
                        isFilled: false,
                        onTap: widget.onOpenAiSimulator!,
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Expanded(
                    child: _DockActionTile(
                      icon: Icons.bar_chart_rounded,
                      label: StringConstants.reports,
                      accentColor: AppColors.moduleNotesLight,
                      isFilled: false,
                      onTap: widget.onOpenInsights,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── 2. Calm Porcelain/Obsidian 2x2 Hairline Crosshair Cashflow Card ──
        RepaintBoundary(
          child: Container(
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: AppRadius.radiusLg,
              border: Border.all(color: palette.divider),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SnapshotMetricTile(
                        label: 'Salary / Income',
                        value: _hideBalance
                            ? '•••••'
                            : CurrencyUtils.format(insights.monthIncome),
                        subtitle: insights.monthIncome > 0
                            ? 'Earned this month'
                            : 'Tap to add income',
                        color: AppColors.success,
                        icon: Icons.south_west_rounded,
                        onTap: widget.onAddIncome,
                      ),
                    ),
                    Container(width: 1, height: 68, color: palette.divider),
                    Expanded(
                      child: _SnapshotMetricTile(
                        label: 'Total Spent',
                        value: _hideBalance
                            ? '•••••'
                            : CurrencyUtils.format(insights.monthExpense),
                        subtitle: insights.totalLimit > 0
                            ? '${insights.spendPercent.round()}% of budget used'
                            : 'Tap to add expense',
                        color: AppColors.error,
                        icon: Icons.north_east_rounded,
                        onTap: widget.onAddExpense,
                      ),
                    ),
                  ],
                ),
                Divider(height: 1, thickness: 1, color: palette.divider),
                Row(
                  children: [
                    Expanded(
                      child: _SnapshotMetricTile(
                        label: 'Net Saved',
                        value: _hideBalance
                            ? '•••••'
                            : CurrencyUtils.format(insights.actualSaved),
                        subtitle:
                            '${insights.savingsRatePercent.clamp(0, 100).round()}% savings rate',
                        color: AppColors.primary,
                        icon: Icons.savings_outlined,
                      ),
                    ),
                    Container(width: 1, height: 68, color: palette.divider),
                    Expanded(
                      child: _SnapshotMetricTile(
                        label: 'Can Spend (Month)',
                        value: _hideBalance
                            ? '•••••'
                            : CurrencyUtils.format(insights.canSpendThisMonth),
                        subtitle:
                            '${insights.daysRemainingInMonth} days remaining',
                        color: AppColors.moduleTime,
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SnapshotMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  const _SnapshotMetricTile({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, size: 12.5, color: color),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: AppText(
                        label,
                        style: text.labelSmall?.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: palette.secondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AppText(
                  value,
                  maxLines: 1,
                  style: text.titleMedium?.copyWith(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: palette.heading,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: AppText(
                  subtitle,
                  style: text.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BalanceLineChart extends StatelessWidget {
  final List<double> points;
  final ValueChanged<int?>? onTouchIndexChanged;

  const _BalanceLineChart({required this.points, this.onTouchIndexChanged});

  @override
  Widget build(BuildContext context) {
    final values = points.isEmpty ? const [0.0, 0.0] : points;
    final minVal = values.reduce(math.min);
    final maxVal = values.reduce(math.max);
    final span = (maxVal - minVal).abs();
    final pad = span == 0 ? (maxVal.abs() * 0.1 + 100) : span * 0.2;

    final spots = <FlSpot>[
      for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i]),
    ];

    return RepaintBoundary(
      child: LineChart(
        duration: Duration.zero,
        LineChartData(
          minY: minVal - pad,
          maxY: maxVal + pad,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            touchCallback: (event, response) {
              if (onTouchIndexChanged == null) return;
              if (!event.isInterestedForInteractions ||
                  response == null ||
                  response.lineBarSpots == null ||
                  response.lineBarSpots!.isEmpty) {
                onTouchIndexChanged!(null);
                return;
              }
              onTouchIndexChanged!(response.lineBarSpots!.first.spotIndex);
            },
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) => touchedSpots
                  .map(
                    (s) => LineTooltipItem(
                      CurrencyUtils.format(s.y),
                      context.text.captionBold.copyWith(
                        color: AppColors.textWhite,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.35,
              gradient: const LinearGradient(
                colors: [AppColors.emeraldGlow, AppColors.moduleMoneyLight],
              ),
              barWidth: 2.8,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, barData) => spot.x == spots.last.x,
                getDotPainter: (spot, percent, barData, index) =>
                    FlDotCirclePainter(
                      radius: 5,
                      color: AppColors.emeraldGlow,
                      strokeWidth: 2.5,
                      strokeColor: AppColors.obsidianEmeraldStart,
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.emeraldGlow.withValues(alpha: 0.28),
                    AppColors.moduleMoney.withValues(alpha: 0.06),
                    AppColors.transparent,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DockActionTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final bool isFilled;
  final VoidCallback onTap;

  const _DockActionTile({
    required this.icon,
    required this.label,
    required this.accentColor,
    required this.isFilled,
    required this.onTap,
  });

  @override
  State<_DockActionTile> createState() => _DockActionTileState();
}

class _DockActionTileState extends State<_DockActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        HapticFeedback.selectionClick();
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.91 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: widget.isFilled
                    ? widget.accentColor
                    : AppColors.textWhite.withValues(alpha: 0.10),
                shape: BoxShape.circle,
                border: widget.isFilled
                    ? null
                    : Border.all(
                        color: AppColors.textWhite.withValues(alpha: 0.16),
                      ),
                boxShadow: widget.isFilled
                    ? [
                        BoxShadow(
                          color: widget.accentColor.withValues(alpha: 0.40),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Icon(
                widget.icon,
                size: 19,
                color: widget.isFilled
                    ? AppColors.textWhite
                    : widget.accentColor,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AppText(
                  widget.label,
                  maxLines: 1,
                  textAlign: TextAlign.center,
                  style: text.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textWhite.withValues(alpha: 0.88),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
