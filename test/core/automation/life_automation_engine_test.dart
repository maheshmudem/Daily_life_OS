import 'package:daily_life_os/core/automation/life_automation_engine.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group(
    'LifeAutomationEngine — Round-Up, Spend Guard & Drift v6 Persistence',
    () {
      test(
        'computes accurate spare-change round-up deltas without artificial sweeps',
        () {
          expect(
            LifeAutomationEngine.computeRoundUpDelta(340, unit: 100),
            60.0,
          );
          expect(
            LifeAutomationEngine.computeRoundUpDelta(185, unit: 100),
            15.0,
          );
          expect(LifeAutomationEngine.computeRoundUpDelta(400, unit: 100), 0.0);
          expect(LifeAutomationEngine.computeRoundUpDelta(0, unit: 100), 0.0);
        },
      );

      test('triggers daily spend guard strictly at or above 85% threshold', () {
        expect(
          LifeAutomationEngine.shouldTriggerSpendGuard(
            spentToday: 840,
            safeDailyLimit: 1000,
          ),
          isFalse,
        );
        expect(
          LifeAutomationEngine.shouldTriggerSpendGuard(
            spentToday: 850,
            safeDailyLimit: 1000,
          ),
          isTrue,
        );
      });

      test(
        'persists automation rule toggles in Drift v6 AutomationRules table',
        () async {
          final db = AppDatabase(NativeDatabase.memory());
          addTearDown(db.close);
          final engine = LifeAutomationEngine(db);

          expect(
            await engine.isRuleEnabled(LifeAutomationEngine.ruleExpenseRoundUp),
            isTrue,
          );
          await engine.setRuleEnabled(
            LifeAutomationEngine.ruleExpenseRoundUp,
            false,
          );
          expect(
            await engine.isRuleEnabled(LifeAutomationEngine.ruleExpenseRoundUp),
            isFalse,
          );
        },
      );
    },
  );
}
