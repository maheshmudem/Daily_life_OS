import 'package:daily_life_os/config/theme/app_colors.dart';
import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/di/injection_container.dart';
import 'package:daily_life_os/features/money/domain/entities/subscription_entity.dart';
import 'package:daily_life_os/features/money/domain/usecases/get_transactions_and_budget_usecase.dart';
import 'package:daily_life_os/features/planner/domain/entities/planner_item_entity.dart';
import 'package:daily_life_os/features/today_hub/domain/entities/habit_entity.dart';
import 'package:daily_life_os/features/today_hub/domain/entities/timeline_item_entity.dart';
import 'package:daily_life_os/features/today_hub/domain/services/life_pulse_engine.dart';
import 'package:daily_life_os/features/today_hub/presentation/bloc/today_hub_bloc.dart';
import 'package:daily_life_os/features/today_hub/presentation/widgets/context_bundle_sheet.dart';
import 'package:daily_life_os/features/today_hub/presentation/widgets/routine_stack_player_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/fake_notification_service.dart';

void main() {
  group('LifePulseEngine, Guided Routine Player & Context Mode HUD Suite', () {
    test(
      'LifePulseEngine computes 0-100 score, Streak Shields, bill amount detection, and renewal insights',
      () {
        const engine = LifePulseEngine();
        final refNow = DateTime(2026, 12, 25, 10, 0);

        expect(
          LifePulseEngine.detectBillAmount('Pay Electricity Bill ₹450'),
          450.0,
        );
        expect(LifePulseEngine.detectBillAmount('Morning Standup'), isNull);

        final snapshot = engine.compute(
          now: refNow,
          habits: [
            HabitEntity(
              id: 1,
              title: 'Drink Water',
              iconCodePoint: 0xe798,
              colorValue: AppColors.primary.toARGB32(),
              streakDays: 14,
              isDoneToday: true,
              createdAt: '2026-12-01',
              completedDates: const [
                '2026-12-20',
                '2026-12-21',
                '2026-12-22',
                '2026-12-23',
                '2026-12-24',
                '2026-12-25',
              ],
            ),
          ],
          timelineItems: [
            TimelineItemEntity(
              id: 1,
              time: '09:00 AM',
              title: 'Deep Focus',
              category: 'Work',
              colorValue: AppColors.primary.toARGB32(),
              iconCodePoint: 0xe8b5,
              isDone: true,
              action: 'Done',
              date: '2026-12-25',
            ),
          ],
          todayPlannerItems: [
            PlannerItemEntity(
              id: 10,
              title: 'Pay Broadband Bill ₹799',
              date: '2026-12-25',
              startTime: '06:00 PM',
              category: 'Personal',
              colorValue: AppColors.moduleTime.toARGB32(),
              iconCodePoint: 0xe8b5,
              isDone: false,
              notes: '',
            ),
          ],
          spend: const DailySpendSnapshot(
            spentToday: 300,
            dailySafeLimit: 1200,
            monthlyBudget: 40000,
            daysRemaining: 10,
          ),
          subscriptions: const [
            SubscriptionEntity(
              id: 1,
              name: 'Netflix 4K',
              amount: 649,
              renewalDate: '2026-12-26',
              autoKillEnabled: true,
              iconCodePoint: 0xe863,
            ),
          ],
        );

        expect(snapshot.score, inInclusiveRange(65, 100));
        expect(snapshot.streakShieldsAvailable, greaterThanOrEqualTo(2));
        expect(snapshot.vectors.length, 4);
        expect(snapshot.sevenDayHabitTrend.length, 7);
        expect(
          snapshot.insights.first.title,
          contains('Netflix 4K renews soon'),
        );
        expect(snapshot.crossModuleSignals.first.detectedBillAmount, 799.0);
      },
    );

    testWidgets(
      'RoutineStackPlayerSheet steps through pending habits and supports Streak Shield skip & completion',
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

        final bloc = sl<TodayHubBloc>()..add(const LoadTodayHub());
        addTearDown(bloc.close);
        await tester.pump(const Duration(milliseconds: 100));

        final loaded = bloc.state as TodayHubLoaded;
        final pending = loaded.habits.where((h) => !h.isDoneToday).toList();
        expect(pending, isNotEmpty);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: RoutineStackPlayerSheet(
                habits: loaded.habits,
                bloc: bloc,
                shieldsAvailable: 2,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Guided Routine Flow'), findsOneWidget);
        expect(find.text(pending.first.title), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('routine_complete_next_btn')),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ContextBundleSheet switches between @Market and @Office and logs contextual expense',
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

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(
              body: ContextBundleSheet(initialContext: '@Market'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Context Mode Bundle'), findsOneWidget);
        await tester.tap(find.text('@Office'));
        await tester.pumpAndSettle();
        expect(find.text('Quick @Office expense'), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('context_expense_title_input')),
          'Team Coffee',
        );
        await tester.enterText(
          find.byKey(const ValueKey('context_expense_amount_input')),
          '280',
        );
        await tester.tap(find.byKey(const ValueKey('context_log_expense_btn')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        final allTx = await db.select(db.transactions).get();
        expect(allTx.map((t) => t.title), contains('Team Coffee'));
      },
    );
  });
}
