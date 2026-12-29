import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/utils/currency_utils.dart';
import 'package:daily_life_os/di/injection_container.dart';
import 'package:daily_life_os/features/money/domain/entities/subscription_entity.dart';
import 'package:daily_life_os/features/money/domain/entities/transaction_entity.dart';
import 'package:daily_life_os/features/money/domain/usecases/money_insights_usecase.dart';
import 'package:daily_life_os/features/planner/domain/entities/planner_item_entity.dart';
import 'package:daily_life_os/features/planner/presentation/widgets/planner_item_card.dart';
import 'package:daily_life_os/features/profile/presentation/pages/profile_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/fake_notification_service.dart';

void main() {
  group('ProfilePage & cross-module UI polish regressions', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      await initDependencies(
        database: db,
        notificationService: FakeNotificationService(),
      );
      CurrencyUtils.setCurrency('INR');
    });

    tearDown(() async {
      await db.close();
    });

    for (final dark in [false, true]) {
      final mode = dark ? 'Dark' : 'Light';
      testWidgets(
        'ProfilePage renders balanced 2x3 avatars, 3x2 currencies with no AED AED, and zero overflow in $mode at 320px 1.3x',
        (tester) async {
          tester.view.physicalSize = const Size(320, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: const ProfilePage(),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('AED AED'), findsNothing);
          expect(find.text('AED'), findsOneWidget);
          expect(find.text('Sunset Focus'), findsOneWidget);
          expect(find.text('Back up and sync'), findsOneWidget);

          // Currency 3x2 symmetric row alignment
          final inrY = tester
              .getCenter(find.byKey(const ValueKey('currency_chip_INR')))
              .dy;
          final usdY = tester
              .getCenter(find.byKey(const ValueKey('currency_chip_USD')))
              .dy;
          final eurY = tester
              .getCenter(find.byKey(const ValueKey('currency_chip_EUR')))
              .dy;
          final gbpY = tester
              .getCenter(find.byKey(const ValueKey('currency_chip_GBP')))
              .dy;
          final aedY = tester
              .getCenter(find.byKey(const ValueKey('currency_chip_AED')))
              .dy;
          final jpyY = tester
              .getCenter(find.byKey(const ValueKey('currency_chip_JPY')))
              .dy;
          expect((inrY - usdY).abs(), lessThan(1.0));
          expect((usdY - eurY).abs(), lessThan(1.0));
          expect((gbpY - aedY).abs(), lessThan(1.0));
          expect((aedY - jpyY).abs(), lessThan(1.0));
          expect(gbpY, greaterThan(inrY));

          // Avatar preset 2x3 symmetric row alignment
          final p0Y = tester
              .getCenter(find.byKey(const ValueKey('avatar_preset_chip_0')))
              .dy;
          final p1Y = tester
              .getCenter(find.byKey(const ValueKey('avatar_preset_chip_1')))
              .dy;
          final p2Y = tester
              .getCenter(find.byKey(const ValueKey('avatar_preset_chip_2')))
              .dy;
          final p3Y = tester
              .getCenter(find.byKey(const ValueKey('avatar_preset_chip_3')))
              .dy;
          expect((p0Y - p1Y).abs(), lessThan(1.0));
          expect((p2Y - p3Y).abs(), lessThan(1.0));
          expect(p2Y, greaterThan(p0Y));
        },
      );
    }

    test(
      'SubscriptionEntity.renewalLabel handles Today, Tomorrow, and plural days cleanly',
      () {
        final now = DateTime.now();
        String iso(DateTime dt) =>
            '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

        final today = SubscriptionEntity(
          id: 1,
          name: 'Test',
          amount: 100,
          renewalDate: iso(now),
          autoKillEnabled: false,
          iconCodePoint: 0xe863,
        );
        final tomorrow = SubscriptionEntity(
          id: 2,
          name: 'Test',
          amount: 100,
          renewalDate: iso(now.add(const Duration(days: 1))),
          autoKillEnabled: false,
          iconCodePoint: 0xe863,
        );
        final threeDays = SubscriptionEntity(
          id: 3,
          name: 'Test',
          amount: 100,
          renewalDate: iso(now.add(const Duration(days: 3))),
          autoKillEnabled: false,
          iconCodePoint: 0xe863,
        );

        expect(today.renewalLabel, contains('(Today)'));
        expect(tomorrow.renewalLabel, contains('(Tomorrow)'));
        expect(tomorrow.renewalLabel, isNot(contains('1 days')));
        expect(threeDays.renewalLabel, contains('(In 3 days)'));
      },
    );

    test(
      'ComputeMoneyInsightsUseCase formats forecast values with currency symbol',
      () {
        const useCase = ComputeMoneyInsightsUseCase();
        final insights = useCase(
          transactions: const [
            TransactionEntity(
              id: 1,
              title: 'Salary',
              amount: 65000,
              category: 'salary',
              mode: 'Bank',
              iconCodePoint: 0xe227,
              type: 'income',
              date: '2026-12-01',
              accountId: 1,
            ),
            TransactionEntity(
              id: 2,
              title: 'Groceries',
              amount: 12000,
              category: 'food',
              mode: 'UPI',
              iconCodePoint: 0xe56c,
              type: 'expense',
              date: '2026-12-10',
              accountId: 1,
            ),
          ],
          month: DateTime(2026, 12, 1),
          categoryBudgets: const [],
          accounts: const [],
          fallbackMonthlyBudget: 40000,
          now: DateTime(2026, 12, 15),
        );

        expect(insights.aiForecastSummary, contains('₹'));
      },
    );

    testWidgets(
      'PlannerItemCard uses clean Things-3 row without redundant footer buttons and toggles via check circle',
      (tester) async {
        bool? toggledValue;
        const doneItem = PlannerItemEntity(
          id: 1,
          title: 'Morning Standup',
          date: '2026-12-28',
          startTime: '09:00',
          endTime: '09:30',
          category: 'Work',
          colorValue: 0xFF6366F1,
          iconCodePoint: 0xe8f9,
          notes: '',
          isDone: true,
          priority: 'medium',
        );
        const pendingItem = PlannerItemEntity(
          id: 2,
          title: 'Gym Workout',
          date: '2026-12-28',
          startTime: '06:00',
          endTime: '07:00',
          category: 'Health',
          colorValue: 0xFFF59E0B,
          iconCodePoint: 0xeb43,
          notes: '',
          isDone: false,
          priority: 'high',
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Column(
                children: [
                  PlannerItemCard(
                    item: doneItem,
                    isDark: false,
                    onToggle: (_) {},
                    onSnooze: () {},
                    onDelete: () {},
                    onEdit: () {},
                  ),
                  PlannerItemCard(
                    item: pendingItem,
                    isDark: false,
                    onToggle: (v) => toggledValue = v,
                    onSnooze: () {},
                    onDelete: () {},
                    onEdit: () {},
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Compact Things-3 row removes redundant footer buttons
        expect(find.text('Snooze +15m'), findsNothing);
        expect(find.text('Mark Done'), findsNothing);
        expect(find.text('Undo'), findsNothing);
        expect(find.text('Morning Standup'), findsOneWidget);
        expect(find.text('Gym Workout'), findsOneWidget);

        // Tapping the pending task's check circle toggles completion directly
        await tester.tap(find.byType(InkResponse).last);
        await tester.pumpAndSettle();
        expect(toggledValue, isTrue);
      },
    );
  });
}
