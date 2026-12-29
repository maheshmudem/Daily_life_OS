import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../domain/services/cashflow_forecast_engine.dart';
import '../bloc/money_state.dart';

/// Flagship 90-Day Predictive Cashflow Runway & Interactive "What-If" Card.
///
/// Built strictly on our 60fps contract: [RepaintBoundary] around the chart,
/// `duration: Duration.zero` on [LineChart], and zero GPU blur layers.
class CashflowRunwayCard extends StatefulWidget {
  final MoneyLoaded state;

  const CashflowRunwayCard({super.key, required this.state});

  @override
  State<CashflowRunwayCard> createState() => _CashflowRunwayCardState();
}

class _CashflowRunwayCardState extends State<CashflowRunwayCard> {
  static const CashflowForecastEngine _engine = CashflowForecastEngine();

  int _horizonDays = 90;
  int _presetIdx =
      0; // 0: Baseline, 1: -15% Spend, 2: Big Purchase, 3: 1m Pause

  CashflowScenario get _activeScenario => switch (_presetIdx) {
    1 => CashflowScenario(horizonDays: _horizonDays, spendAdjustmentPct: -0.15),
    2 => CashflowScenario(
      horizonDays: _horizonDays,
      oneTimePurchaseAmount: 25000,
      purchaseInDays: 14,
    ),
    3 => CashflowScenario(horizonDays: _horizonDays, incomePauseMonths: 1),
    _ => CashflowScenario(horizonDays: _horizonDays),
  };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final state = widget.state;

    final liquid = state.accounts
        .where((a) => a.type != 'investment')
        .fold<double>(0, (s, a) => s + a.balance);
    final startBal = liquid > 0 ? liquid : state.insights.balance;
    final monthlyIncome = state.insights.monthIncome > 0
        ? state.insights.monthIncome
        : state.budget.monthlyBudget;
    final monthlyVariable = math.max(
      0.0,
      state.insights.monthExpense - state.budget.fixedBills,
    );

    final forecast = _engine.forecast(
      liquidBalance: startBal,
      monthlyIncome: monthlyIncome,
      fixedBills: state.budget.fixedBills,
      monthlyVariableSpend: monthlyVariable > 0 ? monthlyVariable : 15000,
      subscriptions: state.subscriptions,
      ious: state.ious,
      scenario: _activeScenario,
    );

    final isHealthy = forecast.daysUntilZeroRunway == null;
    final delta = forecast.deltaVsBaseline;
    final runwayLabel = isHealthy
        ? 'Safe > ${_horizonDays}d'
        : 'Dip in ${forecast.daysUntilZeroRunway}d';
    final statusColor = isHealthy ? AppColors.emeraldGlow : AppColors.warning;

    const presets = [
      'Current pace',
      '-15% spend',
      '₹25k purchase',
      '1m income pause',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPremiumHeroCard.emerald(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.labelSmall(
                          '$_horizonDays-Day Cashflow Forecast',
                          color: AppColors.textWhite.withValues(alpha: 0.72),
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 3),
                        AppText(
                          CurrencyUtils.format(
                            forecast.projectedEndBalance,
                            decimals: 0,
                          ),
                          style: text.headlineSmall?.copyWith(
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.7,
                            color: AppColors.textWhite,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.16),
                      borderRadius: AppRadius.radiusFull,
                      border: Border.all(
                        color: statusColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: AppText.labelSmall(
                      runwayLabel,
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              if (delta.abs() >= 1) ...[
                const SizedBox(height: 4),
                AppText.labelSmall(
                  '${delta >= 0 ? '+' : '-'}${CurrencyUtils.format(delta.abs(), decimals: 0)} vs current pace',
                  color: delta >= 0 ? AppColors.emeraldGlow : AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ],
              const SizedBox(height: 12),

              // Horizon pills (30d / 60d / 90d)
              Row(
                children: [
                  for (final days in const [30, 60, 90]) ...[
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _horizonDays = days);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _horizonDays == days
                              ? AppColors.textWhite.withValues(alpha: 0.20)
                              : AppColors.textWhite.withValues(alpha: 0.08),
                          borderRadius: AppRadius.radiusFull,
                          border: Border.all(
                            color: _horizonDays == days
                                ? AppColors.textWhite.withValues(alpha: 0.34)
                                : AppColors.transparent,
                          ),
                        ),
                        child: AppText.labelSmall(
                          '${days}d',
                          color: AppColors.textWhite,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: AppText.labelSmall(
                        'Burn ${CurrencyUtils.format(forecast.dailyBurnRate, decimals: 0)}/day',
                        color: AppColors.textWhite.withValues(alpha: 0.72),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 60fps RepaintBoundary Forecast Spline
              SizedBox(
                height: 108,
                child: _ForecastSplineChart(
                  scenarioPoints: forecast.scenarioPoints,
                  baselinePoints: forecast.baselinePoints,
                  showBaseline: !_activeScenario.isBaseline,
                ),
              ),
              const SizedBox(height: 12),

              // Interactive What-If Scenario Pills
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(presets.length, (i) {
                    final selected = _presetIdx == i;
                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _presetIdx = i);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5.5,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.emeraldGlow.withValues(alpha: 0.22)
                                : AppColors.textWhite.withValues(alpha: 0.10),
                            borderRadius: AppRadius.radiusFull,
                            border: Border.all(
                              color: selected
                                  ? AppColors.emeraldGlow.withValues(
                                      alpha: 0.55,
                                    )
                                  : AppColors.textWhite.withValues(alpha: 0.16),
                            ),
                          ),
                          child: AppText.labelSmall(
                            presets[i],
                            color: selected
                                ? AppColors.emeraldGlow
                                : AppColors.textWhite.withValues(alpha: 0.85),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: AppRadius.radiusMd,
            border: Border.all(color: palette.divider),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.labelSmall(
                      'Lowest projected dip',
                      color: palette.caption,
                    ),
                    AppText.titleSmall(
                      CurrencyUtils.format(forecast.lowestBalance, decimals: 0),
                      color: forecast.lowestBalance < 0
                          ? AppColors.error
                          : palette.heading,
                      fontWeight: FontWeight.w800,
                    ),
                  ],
                ),
              ),
              Container(width: 1, height: 28, color: palette.divider),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.labelSmall(
                      'Est. monthly surplus',
                      color: palette.caption,
                    ),
                    AppText.titleSmall(
                      CurrencyUtils.signed(
                        forecast.projectedMonthlySurplus.abs(),
                        isCredit: forecast.projectedMonthlySurplus >= 0,
                        decimals: 0,
                      ),
                      color: forecast.projectedMonthlySurplus >= 0
                          ? AppColors.success
                          : AppColors.error,
                      fontWeight: FontWeight.w800,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ForecastSplineChart extends StatelessWidget {
  final List<ForecastPoint> scenarioPoints;
  final List<ForecastPoint> baselinePoints;
  final bool showBaseline;

  const _ForecastSplineChart({
    required this.scenarioPoints,
    required this.baselinePoints,
    required this.showBaseline,
  });

  @override
  Widget build(BuildContext context) {
    final allVals = [
      ...scenarioPoints.map((p) => p.balance),
      if (showBaseline) ...baselinePoints.map((p) => p.balance),
    ];
    if (allVals.isEmpty) return const SizedBox.shrink();

    final minVal = allVals.reduce(math.min);
    final maxVal = allVals.reduce(math.max);
    final pad = math.max((maxVal - minVal) * 0.16, 1000.0);

    final mainSpots = scenarioPoints
        .map((p) => FlSpot(p.dayOffset.toDouble(), p.balance))
        .toList();
    final baseSpots = baselinePoints
        .map((p) => FlSpot(p.dayOffset.toDouble(), p.balance))
        .toList();

    return RepaintBoundary(
      child: LineChart(
        duration: Duration.zero,
        LineChartData(
          minY: minVal - pad,
          maxY: maxVal + pad,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            if (showBaseline)
              LineChartBarData(
                spots: baseSpots,
                isCurved: true,
                color: AppColors.textWhite.withValues(alpha: 0.34),
                barWidth: 1.6,
                dashArray: const [4, 4],
                dotData: const FlDotData(show: false),
              ),
            LineChartBarData(
              spots: mainSpots,
              isCurved: true,
              curveSmoothness: 0.3,
              gradient: const LinearGradient(
                colors: [AppColors.emeraldGlow, AppColors.moduleMoneyLight],
              ),
              barWidth: 2.6,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, _) => spot.x == mainSpots.last.x,
                getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                  radius: 4.5,
                  color: AppColors.emeraldGlow,
                  strokeWidth: 2,
                  strokeColor: AppColors.obsidianEmeraldStart,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.emeraldGlow.withValues(alpha: 0.24),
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
