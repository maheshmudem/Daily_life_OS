import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/di/injection_container.dart';
import 'package:daily_life_os/features/money/data/datasources/life_goals_service.dart';
import 'package:daily_life_os/features/money/data/datasources/merchant_rules_service.dart';
import 'package:daily_life_os/features/money/domain/usecases/money_insights_usecase.dart';
import 'package:daily_life_os/features/money/domain/entities/money_settings_entity.dart';
import 'package:daily_life_os/features/money/domain/entities/transaction_entity.dart';
import 'package:daily_life_os/features/money/presentation/bloc/money_state.dart';
import 'package:daily_life_os/features/money/presentation/widgets/cashflow_runway_card.dart';
import 'package:daily_life_os/features/money/presentation/widgets/savings_pockets_card.dart';
import 'package:daily_life_os/features/planner/presentation/widgets/auto_plan_preview_sheet.dart';
import 'package:daily_life_os/features/profile/presentation/widgets/automations_card.dart';
import 'package:daily_life_os/features/today_hub/data/datasources/daily_energy_service.dart';
import 'package:daily_life_os/features/today_hub/presentation/widgets/morning_kickoff_sheet.dart';
import 'package:daily_life_os/features/today_hub/presentation/widgets/weekly_review_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notifications/fake_notification_service.dart';

void main() {
  group('V2.0 Next-Gen Features — Drift v6 & Light/Dark UI Regression Suite', () {
    test(
      'Drift v6 persists MerchantRules, LifeGoals, and DailyEnergyLogs cleanly',
      () async {
        SharedPreferences.setMockInitialValues({});
        FlutterSecureStorage.setMockInitialValues({});
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await initDependencies(
          database: db,
          notificationService: FakeNotificationService(),
        );
        await DatabaseSeeder.seedIfEmpty(db);

        // MerchantRules
        final merchantRules = sl<MerchantRulesService>();
        await merchantRules.learnRule(
          displayTitle: 'Swiggy Instamart',
          categoryKey: 'food',
          defaultMode: 'UPI',
        );
        final loadedRules = await merchantRules.loadRules();
        expect(loadedRules['swiggy instamart']?.categoryKey, 'food');

        // LifeGoals
        final goalsService = sl<LifeGoalsService>();
        final goals = await goalsService.loadGoals();
        expect(goals.length, greaterThanOrEqualTo(2));
        final initialSaved = goals.first.savedAmount;
        await goalsService.topUpGoal(goals.first.id, 1500);
        final updatedGoals = await goalsService.loadGoals();
        expect(updatedGoals.first.savedAmount, initialSaved + 1500);

        // DailyEnergyLogs
        final energyService = sl<DailyEnergyService>();
        await energyService.saveTodayEnergy(
          energyLevel: 3,
          focusIntention: 'Ship V2.0 cleanly',
        );
        final todayEnergy = await energyService.getTodayLog();
        expect(todayEnergy?.energyLevel, 3);
        expect(todayEnergy?.focusIntention, 'Ship V2.0 cleanly');
      },
    );

    for (final dark in [false, true]) {
      final mode = dark ? 'Dark' : 'Light';
      testWidgets(
        'V2.0 SavingsPocketsCard, CashflowRunwayCard, and AutomationsCard render cleanly without overflow or GPU blurs ($mode)',
        (tester) async {
          SharedPreferences.setMockInitialValues({});
          FlutterSecureStorage.setMockInitialValues({});
          final db = AppDatabase(NativeDatabase.memory());
          addTearDown(db.close);
          await initDependencies(
            database: db,
            notificationService: FakeNotificationService(),
          );
          await DatabaseSeeder.seedIfEmpty(db);

          tester.view.physicalSize = const Size(360, 820);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final dummyState = MoneyLoaded(
            transactions: const [],
            budget: const BudgetEntity(
              monthlyBudget: 40000,
              fixedBills: 8000,
              totalSpent: 22000,
            ),
            subscriptions: const [],
            ious: const [],
            allTransactions: const [],
            selectedMonth: DateTime(2026, 12, 1),
            monthTransactions: const [],
            categoryBudgets: const [],
            categoryLimits: const {},
            accounts: const [],
            insights: const ComputeMoneyInsightsUseCase()(
              transactions: const [],
              month: DateTime(2026, 12, 1),
              categoryBudgets: const [],
              accounts: const [],
              fallbackMonthlyBudget: 40000,
            ),
            settings: const MoneySettingsEntity(),
          );

          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SavingsPocketsCard(),
                    const SizedBox(height: 16),
                    CashflowRunwayCard(state: dummyState),
                    const SizedBox(height: 16),
                    const AutomationsCard(),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Savings Pockets'), findsOneWidget);
          expect(find.text('90-Day Cashflow Forecast'), findsOneWidget);
          expect(find.byType(BackdropFilter), findsNothing);
          expect(find.byType(ShaderMask), findsNothing);
        },
      );
    }

    testWidgets(
      'MorningKickoffSheet, AutoPlanPreviewSheet, and WeeklyReviewSheet open and render without errors',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        FlutterSecureStorage.setMockInitialValues({});
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await initDependencies(
          database: db,
          notificationService: FakeNotificationService(),
        );
        await DatabaseSeeder.seedIfEmpty(db);

        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: Column(
                children: [
                  Expanded(child: MorningKickoffSheet(safeDailyLimit: 1500)),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Morning Kickoff'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(body: AutoPlanPreviewSheet(allTasks: [])),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Auto-Plan Today'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: const Scaffold(body: WeeklyReviewSheet()),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Weekly Life Review'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
