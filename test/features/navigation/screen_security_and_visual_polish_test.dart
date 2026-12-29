import 'package:daily_life_os/config/theme/app_colors.dart';
import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/core/services/screen_security_service.dart';
import 'package:daily_life_os/di/injection_container.dart';
import 'package:daily_life_os/features/navigation/presentation/pages/main_navigation_shell.dart';
import 'package:daily_life_os/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:daily_life_os/features/planner/presentation/widgets/set_reminder_card.dart';
import 'package:daily_life_os/features/today_hub/domain/services/life_pulse_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/fake_notification_service.dart';

void main() {
  const securityChannel = MethodChannel('com.dailylifeos.app/security');

  group('Tab-scoped FLAG_SECURE lifecycle', () {
    late AppDatabase db;
    late List<bool> secureCalls;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      secureCalls = <bool>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(securityChannel, (call) async {
            if (call.method == 'setSecureScreen') {
              final args = call.arguments as Map<Object?, Object?>?;
              secureCalls.add((args?['enabled'] as bool?) ?? false);
            }
            return null;
          });

      db = AppDatabase(NativeDatabase.memory());
      await initDependencies(
        database: db,
        notificationService: FakeNotificationService(),
      );
      await DatabaseSeeder.seedIfEmpty(db);
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(securityChannel, null);
      await db.close();
    });

    testWidgets(
      'enables FLAG_SECURE on Vault tab and clears it immediately when switching back to Today',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 2.75;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MainNavigationShell(),
          ),
        );
        await tester.pumpAndSettle();

        final security = sl<ScreenSecurityService>();
        expect(security.isSecure, isFalse);

        // Enter Vault (tab index 4)
        await tester.tap(
          find.descendant(
            of: find.byType(BottomNavigationBar),
            matching: find.text('Vault'),
          ),
        );
        await tester.pumpAndSettle();
        expect(security.isSecure, isTrue);
        expect(secureCalls.last, isTrue);

        // Leave Vault back to Today (tab index 0) — VaultPage stays mounted in
        // IndexedStack, yet FLAG_SECURE must clear immediately.
        await tester.tap(
          find.descendant(
            of: find.byType(BottomNavigationBar),
            matching: find.text('Today'),
          ),
        );
        await tester.pumpAndSettle();
        expect(security.isSecure, isFalse);
        expect(secureCalls.last, isFalse);

        // Re-entering already-mounted VaultPage re-enables FLAG_SECURE.
        await tester.tap(
          find.descendant(
            of: find.byType(BottomNavigationBar),
            matching: find.text('Vault'),
          ),
        );
        await tester.pumpAndSettle();
        expect(security.isSecure, isTrue);
        expect(secureCalls.last, isTrue);

        // Switching to Planner also clears FLAG_SECURE.
        await tester.tap(
          find.descendant(
            of: find.byType(BottomNavigationBar),
            matching: find.text('Planner'),
          ),
        );
        await tester.pumpAndSettle();
        expect(security.isSecure, isFalse);
        expect(secureCalls.last, isFalse);
      },
    );
  });

  group('Visual layout polish regressions', () {
    testWidgets(
      'SetReminderCard keeps priority pill completely unclipped on 360dp phone width',
      (tester) async {
        final ctrl = TextEditingController();
        addTearDown(ctrl.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SetReminderCard(
                      controller: ctrl,
                      selectedTime: const TimeOfDay(hour: 9, minute: 0),
                      selectedCategory: 'Personal',
                      categoryColor: AppColors.primary,
                      categoryIcon: Icons.person_rounded,
                      selectedPriority: 'medium',
                      isDark: false,
                      onPickTime: () {},
                      onCycleCategory: () {},
                      onCyclePriority: () {},
                      onSubmit: () {},
                      onOpenFullOptions: () {},
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final cardRect = tester.getRect(find.byType(SetReminderCard));
        final medRect = tester.getRect(find.text('Med'));
        final btnRect = tester.getRect(find.byType(FilledButton));
        // Priority label must sit completely inside the 360dp card without
        // colliding horizontally with the Set Reminder button.
        expect(medRect.left, greaterThanOrEqualTo(cardRect.left));
        expect(medRect.right, lessThanOrEqualTo(cardRect.right));
        expect(medRect.overlaps(btnRect), isFalse);
        expect(btnRect.top, greaterThanOrEqualTo(medRect.bottom));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Onboarding lays out badge colors in a 2x2 grid and currencies in a 3x2 grid with no orphan rows',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.lightTheme, home: const OnboardingPage()),
        );
        await tester.pumpAndSettle();

        // Step 1: 2x2 badge colors — Indigo & Teal share row 1, Amber & Emerald share row 2.
        final indigoY = tester.getCenter(find.text('Indigo')).dy;
        final tealY = tester.getCenter(find.text('Teal')).dy;
        final amberY = tester.getCenter(find.text('Amber')).dy;
        final emeraldY = tester.getCenter(find.text('Emerald')).dy;
        expect((indigoY - tealY).abs(), lessThan(1.0));
        expect((amberY - emeraldY).abs(), lessThan(1.0));
        expect(amberY, greaterThan(indigoY));

        // Advance to Step 2
        await tester.tap(find.byKey(const Key('onboarding_primary_button')));
        await tester.pumpAndSettle();

        // Step 2: 3x2 currencies — INR/USD/EUR share row 1, GBP/AED/JPY share row 2.
        final inrY = tester.getCenter(find.text('INR')).dy;
        final usdY = tester.getCenter(find.text('USD')).dy;
        final eurY = tester.getCenter(find.text('EUR')).dy;
        final gbpY = tester.getCenter(find.text('GBP')).dy;
        final aedY = tester.getCenter(find.text('AED')).dy;
        final jpyY = tester.getCenter(find.text('JPY')).dy;
        expect((inrY - usdY).abs(), lessThan(1.0));
        expect((usdY - eurY).abs(), lessThan(1.0));
        expect((gbpY - aedY).abs(), lessThan(1.0));
        expect((aedY - jpyY).abs(), lessThan(1.0));
        expect(gbpY, greaterThan(inrY));
      },
    );

    test(
      'LifePulseEngine assigns four visually distinct hues to its vectors',
      () {
        const engine = LifePulseEngine();
        final snapshot = engine.compute(
          habits: const [],
          timelineItems: const [],
        );
        final colors = snapshot.vectors.map((v) => v.color).toList();
        expect(colors.length, 4);
        expect(colors.toSet().length, 4);
        final protection = snapshot.vectors.firstWhere(
          (v) => v.label == 'Protection',
        );
        expect(protection.color, AppColors.moduleNotes);
        expect(protection.color, isNot(equals(AppColors.primary)));
      },
    );
  });
}
