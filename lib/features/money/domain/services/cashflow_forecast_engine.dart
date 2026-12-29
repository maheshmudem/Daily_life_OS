import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../entities/subscription_entity.dart';

/// Interactive "What-If" adjustments for the 90-Day Cashflow Runway Simulator.
@immutable
class CashflowScenario extends Equatable {
  final int horizonDays; // 30 | 60 | 90
  final double spendAdjustmentPct; // e.g., -0.15 = cut variable spend 15%
  final double oneTimePurchaseAmount;
  final int purchaseInDays;
  final int incomePauseMonths;
  final bool includePendingIous;

  const CashflowScenario({
    this.horizonDays = 90,
    this.spendAdjustmentPct = 0.0,
    this.oneTimePurchaseAmount = 0.0,
    this.purchaseInDays = 14,
    this.incomePauseMonths = 0,
    this.includePendingIous = true,
  });

  bool get isBaseline =>
      spendAdjustmentPct == 0.0 &&
      oneTimePurchaseAmount == 0.0 &&
      incomePauseMonths == 0;

  CashflowScenario copyWith({
    int? horizonDays,
    double? spendAdjustmentPct,
    double? oneTimePurchaseAmount,
    int? purchaseInDays,
    int? incomePauseMonths,
    bool? includePendingIous,
  }) {
    return CashflowScenario(
      horizonDays: horizonDays ?? this.horizonDays,
      spendAdjustmentPct: spendAdjustmentPct ?? this.spendAdjustmentPct,
      oneTimePurchaseAmount:
          oneTimePurchaseAmount ?? this.oneTimePurchaseAmount,
      purchaseInDays: purchaseInDays ?? this.purchaseInDays,
      incomePauseMonths: incomePauseMonths ?? this.incomePauseMonths,
      includePendingIous: includePendingIous ?? this.includePendingIous,
    );
  }

  @override
  List<Object?> get props => [
    horizonDays,
    spendAdjustmentPct,
    oneTimePurchaseAmount,
    purchaseInDays,
    incomePauseMonths,
    includePendingIous,
  ];
}

@immutable
class ForecastPoint extends Equatable {
  final int dayOffset;
  final DateTime date;
  final double balance;

  const ForecastPoint({
    required this.dayOffset,
    required this.date,
    required this.balance,
  });

  @override
  List<Object?> get props => [dayOffset, date, balance];
}

@immutable
class CashflowForecastSnapshot extends Equatable {
  final List<ForecastPoint> scenarioPoints;
  final List<ForecastPoint> baselinePoints;
  final double startingBalance;
  final double projectedEndBalance;
  final double baselineEndBalance;
  final double lowestBalance;
  final DateTime lowestBalanceDate;
  final int? daysUntilZeroRunway;
  final double dailyBurnRate;
  final double projectedMonthlySurplus;

  const CashflowForecastSnapshot({
    required this.scenarioPoints,
    required this.baselinePoints,
    required this.startingBalance,
    required this.projectedEndBalance,
    required this.baselineEndBalance,
    required this.lowestBalance,
    required this.lowestBalanceDate,
    required this.daysUntilZeroRunway,
    required this.dailyBurnRate,
    required this.projectedMonthlySurplus,
  });

  double get deltaVsBaseline => projectedEndBalance - baselineEndBalance;

  @override
  List<Object?> get props => [
    scenarioPoints,
    baselinePoints,
    startingBalance,
    projectedEndBalance,
    baselineEndBalance,
    lowestBalance,
    lowestBalanceDate,
    daysUntilZeroRunway,
    dailyBurnRate,
    projectedMonthlySurplus,
  ];
}

/// Pure-Dart forward-looking 30 / 60 / 90-day cashflow & runway forecaster.
///
/// Factors in current liquid balance, monthly salary/income cadence, fixed
/// monthly bills, scheduled [SubscriptionEntity] renewals, pending [IouEntity]
/// collections/payables, and rolling daily variable burn rate.
class CashflowForecastEngine {
  const CashflowForecastEngine();

  CashflowForecastSnapshot forecast({
    required double liquidBalance,
    required double monthlyIncome,
    required double fixedBills,
    required double monthlyVariableSpend,
    List<SubscriptionEntity> subscriptions = const [],
    List<IouEntity> ious = const [],
    CashflowScenario scenario = const CashflowScenario(),
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final today = DateTime(refNow.year, refNow.month, refNow.day);
    final horizon = scenario.horizonDays.clamp(7, 180);

    final baseDailyBurn = (monthlyVariableSpend / 30.0).clamp(
      0.0,
      double.infinity,
    );
    final monthlySubs = subscriptions.fold<double>(0, (s, x) => s + x.amount);

    final baseline = _simulate(
      startBalance: liquidBalance,
      today: today,
      horizon: horizon,
      monthlyIncome: monthlyIncome,
      fixedBills: fixedBills,
      dailyVariableBurn: baseDailyBurn,
      subscriptions: subscriptions,
      ious: ious,
      scenario: CashflowScenario(
        horizonDays: horizon,
        includePendingIous: scenario.includePendingIous,
      ),
    );

    final simulated = scenario.isBaseline
        ? baseline
        : _simulate(
            startBalance: liquidBalance,
            today: today,
            horizon: horizon,
            monthlyIncome: monthlyIncome,
            fixedBills: fixedBills,
            dailyVariableBurn: baseDailyBurn,
            subscriptions: subscriptions,
            ious: ious,
            scenario: scenario,
          );

    final adjustedMonthlyBurn =
        monthlyVariableSpend *
        (1.0 + scenario.spendAdjustmentPct).clamp(0.1, 3.0);
    final projectedMonthlySurplus =
        monthlyIncome - fixedBills - monthlySubs - adjustedMonthlyBurn;

    return CashflowForecastSnapshot(
      scenarioPoints: simulated.points,
      baselinePoints: baseline.points,
      startingBalance: liquidBalance,
      projectedEndBalance: simulated.endBalance,
      baselineEndBalance: baseline.endBalance,
      lowestBalance: simulated.lowestBalance,
      lowestBalanceDate: simulated.lowestBalanceDate,
      daysUntilZeroRunway: simulated.daysUntilZero,
      dailyBurnRate:
          baseDailyBurn * (1.0 + scenario.spendAdjustmentPct).clamp(0.1, 3.0),
      projectedMonthlySurplus: projectedMonthlySurplus,
    );
  }

  ({
    List<ForecastPoint> points,
    double endBalance,
    double lowestBalance,
    DateTime lowestBalanceDate,
    int? daysUntilZero,
  })
  _simulate({
    required double startBalance,
    required DateTime today,
    required int horizon,
    required double monthlyIncome,
    required double fixedBills,
    required double dailyVariableBurn,
    required List<SubscriptionEntity> subscriptions,
    required List<IouEntity> ious,
    required CashflowScenario scenario,
  }) {
    final adjustedBurn =
        dailyVariableBurn * (1.0 + scenario.spendAdjustmentPct).clamp(0.1, 3.0);

    // Map subscription renewal day-of-month -> total renewal cost
    final subsByDay = <int, double>{};
    for (final sub in subscriptions) {
      final parsed = DateTime.tryParse(sub.renewalDate);
      final dayOfMonth = (parsed?.day ?? 15).clamp(1, 28);
      subsByDay[dayOfMonth] = (subsByDay[dayOfMonth] ?? 0) + sub.amount;
    }

    double lentTotal = 0;
    double borrowedTotal = 0;
    if (scenario.includePendingIous) {
      for (final iou in ious) {
        if (iou.isSettled) continue;
        if (iou.isLent) {
          lentTotal += iou.amount;
        } else {
          borrowedTotal += iou.amount;
        }
      }
    }

    final points = <ForecastPoint>[];
    var balance = startBalance;
    var lowest = startBalance;
    var lowestDate = today;
    int? daysUntilZero = balance <= 0 ? 0 : null;
    var incomeCyclesSeen = 0;

    final step = horizon >= 60 ? 3 : 2;
    points.add(ForecastPoint(dayOffset: 0, date: today, balance: balance));

    for (var day = 1; day <= horizon; day++) {
      final date = today.add(Duration(days: day));

      // Daily variable spend
      balance -= adjustedBurn;

      // Monthly salary / income on the 1st of each upcoming month
      if (date.day == 1 && monthlyIncome > 0) {
        incomeCyclesSeen++;
        if (incomeCyclesSeen > scenario.incomePauseMonths) {
          balance += monthlyIncome;
        }
      }

      // Fixed recurring bills on the 5th of each month
      if (date.day == 5 && fixedBills > 0) {
        balance -= fixedBills;
      }

      // Subscription renewals on their billing day
      final subCharge = subsByDay[math.min(date.day, 28)];
      if (subCharge != null) {
        balance -= subCharge;
      }

      // Unsettled IOU settlements (conservative: payable day 7, receivable day 12)
      if (day == 7 && borrowedTotal > 0) {
        balance -= borrowedTotal;
      }
      if (day == 12 && lentTotal > 0) {
        balance += lentTotal;
      }

      // Optional What-If one-time big purchase
      if (scenario.oneTimePurchaseAmount > 0 &&
          day == scenario.purchaseInDays) {
        balance -= scenario.oneTimePurchaseAmount;
      }

      if (balance < lowest) {
        lowest = balance;
        lowestDate = date;
      }
      if (daysUntilZero == null && balance <= 0) {
        daysUntilZero = day;
      }

      if (day % step == 0 || day == horizon) {
        points.add(ForecastPoint(dayOffset: day, date: date, balance: balance));
      }
    }

    return (
      points: points,
      endBalance: balance,
      lowestBalance: lowest,
      lowestBalanceDate: lowestDate,
      daysUntilZero: daysUntilZero,
    );
  }
}
