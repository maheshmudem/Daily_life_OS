import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/di/injection_container.dart';
import 'package:daily_life_os/features/command_palette/domain/services/omnibar_command_evaluator.dart';
import 'package:daily_life_os/features/command_palette/presentation/widgets/global_command_palette_sheet.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/fake_notification_service.dart';

void main() {
  group('OmnibarCommandEvaluator & Actionable ⌘K Palette Suite', () {
    const evaluator = OmnibarCommandEvaluator();
    final refNow = DateTime(2026, 12, 25, 10, 0);

    test(
      'evaluates inline arithmetic expressions and rejects division by 0',
      () {
        final split = evaluator.evaluate('= 1450 / 2', now: refNow);
        expect(split, isNotNull);
        expect(split!.kind, OmnibarIntentKind.mathResult);
        expect(split.mathFormattedValue, '725');

        final nested = evaluator.evaluate('(1200 + 300) * 1.18', now: refNow);
        expect(nested?.mathFormattedValue, '1770');

        // Bare year without '=' or operator should remain normal search
        expect(evaluator.evaluate('2026', now: refNow), isNull);
        // Division by zero returns null safely
        expect(evaluator.evaluate('= 500 / 0', now: refNow), isNull);
      },
    );

    test(
      'parses /pay, natural language spent, /task, /habit, /dark, and @Market',
      () {
        final pay = evaluator.evaluate('/pay 320 coffee', now: refNow);
        expect(pay?.kind, OmnibarIntentKind.logExpense);
        expect(pay?.amount, 320);
        expect(pay?.categoryKey, 'food');

        final nlp = evaluator.evaluate(
          'spent 450 on electricity bill',
          now: refNow,
        );
        expect(nlp?.kind, OmnibarIntentKind.logExpense);
        expect(nlp?.amount, 450);
        expect(nlp?.categoryKey, 'bills');

        final task = evaluator.evaluate(
          '/task Call bank tomorrow 5pm',
          now: refNow,
        );
        expect(task?.kind, OmnibarIntentKind.createTask);
        expect(task?.itemTitle, 'Call bank');
        expect(task?.timeLabel, '05:00 PM');
        expect(task?.targetDate?.day, 26);

        final habit = evaluator.evaluate('/habit water', now: refNow);
        expect(habit?.kind, OmnibarIntentKind.toggleHabit);

        final dark = evaluator.evaluate('/dark', now: refNow);
        expect(dark?.kind, OmnibarIntentKind.switchTheme);
        expect(dark?.themeMode, 'dark');

        final ctx = evaluator.evaluate('@Market', now: refNow);
        expect(ctx?.kind, OmnibarIntentKind.openContext);
        expect(ctx?.contextTag, '@Market');
      },
    );

    testWidgets(
      'GlobalCommandPaletteSheet previews and executes live /pay command directly into SQLite',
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
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: ElevatedButton(
                    onPressed: () => GlobalCommandPaletteSheet.show(
                      context,
                      onNavigateTab: (_) {},
                      onOpenQuickCapture: (_) {},
                    ),
                    child: const Text('Open'),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('command_palette_search_input')),
          '/pay 340 Matcha Latte',
        );
        await tester.pumpAndSettle();

        final previewCard = find.byKey(
          const ValueKey('omnibar_instant_action_card'),
        );
        expect(previewCard, findsOneWidget);

        await tester.tap(previewCard);
        await tester.pumpAndSettle();

        final allTx = await db.select(db.transactions).get();
        expect(allTx.map((t) => t.title), contains('Matcha Latte'));
      },
    );
  });
}
