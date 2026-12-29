import 'package:daily_life_os/features/money/domain/entities/subscription_entity.dart';
import 'package:daily_life_os/features/money/domain/services/cashflow_forecast_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = CashflowForecastEngine();
  final fixedNow = DateTime(2026, 12, 29);

  group('CashflowForecastEngine — 30/60/90-Day Runway & What-If Scenarios', () {
    test(
      'projects positive surplus and safe runway on healthy monthly cashflow',
      () {
        final res = engine.forecast(
          liquidBalance: 90000,
          monthlyIncome: 65000,
          fixedBills: 10000,
          monthlyVariableSpend: 18000,
          subscriptions: const [
            SubscriptionEntity(
              id: 1,
              name: 'Netflix',
              amount: 649,
              renewalDate: '2026-12-15',
              autoKillEnabled: false,
              iconCodePoint: 0,
            ),
          ],
          now: fixedNow,
        );

        expect(res.scenarioPoints.length, greaterThan(10));
        expect(res.daysUntilZeroRunway, isNull);
        expect(res.projectedEndBalance, greaterThan(res.startingBalance));
        expect(res.projectedMonthlySurplus, greaterThan(30000));
      },
    );

    test(
      '-15% spend reduction improves projected 90-day balance over baseline',
      () {
        final res = engine.forecast(
          liquidBalance: 50000,
          monthlyIncome: 50000,
          fixedBills: 10000,
          monthlyVariableSpend: 30000,
          scenario: const CashflowScenario(
            horizonDays: 90,
            spendAdjustmentPct: -0.15,
          ),
          now: fixedNow,
        );

        expect(res.deltaVsBaseline, greaterThan(10000));
        expect(res.projectedEndBalance, greaterThan(res.baselineEndBalance));
      },
    );

    test(
      'detects zero-runway day accurately under big purchase + income pause',
      () {
        final res = engine.forecast(
          liquidBalance: 30000,
          monthlyIncome: 40000,
          fixedBills: 12000,
          monthlyVariableSpend: 30000,
          scenario: const CashflowScenario(
            horizonDays: 90,
            oneTimePurchaseAmount: 20000,
            purchaseInDays: 5,
            incomePauseMonths: 2,
          ),
          now: fixedNow,
        );

        expect(res.daysUntilZeroRunway, isNotNull);
        expect(res.daysUntilZeroRunway!, lessThanOrEqualTo(30));
        expect(res.lowestBalance, lessThanOrEqualTo(0));
      },
    );
  });
}
