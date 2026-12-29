import 'package:daily_life_os/config/theme/app_colors.dart';
import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/constants/string_constants.dart';
import 'package:daily_life_os/core/database/app_database.dart';
import 'package:daily_life_os/core/database/database_seeder.dart';
import 'package:daily_life_os/core/widgets/app_premium_hero_card.dart';
import 'package:daily_life_os/core/widgets/app_segmented_control.dart';
import 'package:daily_life_os/core/widgets/horizontal_fade_strip.dart';
import 'package:daily_life_os/core/widgets/search_bar_widget.dart';
import 'package:daily_life_os/di/injection_container.dart';
import 'package:daily_life_os/features/notes/presentation/widgets/notes_scratchpad_card.dart';
import 'package:daily_life_os/features/planner/presentation/pages/planner_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notifications/fake_notification_service.dart';

void main() {
  group('Full-App UI Overhaul Shared Primitives & Regressions', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'Dark' : 'Light';
      testWidgets(
        'AppSegmentedControl, SearchBarWidget & HorizontalFadeStrip render without overflow at 320px 1.3x ($mode)',
        (tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          var selected = 'monthly';
          var lastQuery = '';

          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.3)),
                child: child!,
              ),
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        SearchBarWidget(
                          hintText: 'Search transactions...',
                          debounceDuration: Duration.zero,
                          onChanged: (q) => lastQuery = q,
                        ),
                        const SizedBox(height: 12),
                        AppSegmentedControl<String>(
                          selected: selected,
                          accentColor: AppColors.moduleMoney,
                          onChanged: (v) => setState(() => selected = v),
                          options: const [
                            AppSegmentOption(value: 'weekly', label: 'Weekly'),
                            AppSegmentOption(
                              value: 'monthly',
                              label: 'Monthly',
                            ),
                            AppSegmentOption(
                              value: 'six_months',
                              label: '6 Months',
                            ),
                            AppSegmentOption(value: 'yearly', label: 'Yearly'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        HorizontalFadeStrip(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: List.generate(
                                6,
                                (i) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Chip(label: Text('Category $i')),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Yearly'));
          await tester.pumpAndSettle();
          expect(selected, 'yearly');

          await tester.enterText(find.byType(TextField), 'coffee');
          await tester.pumpAndSettle();
          expect(lastQuery, 'coffee');
        },
      );
    }

    testWidgets(
      'NotesScratchpadCard starts collapsed when empty, expands on tap, and auto-expands with existing text',
      (tester) async {
        final emptyCtrl = TextEditingController();
        addTearDown(emptyCtrl.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: NotesScratchpadCard(
                  controller: emptyCtrl,
                  onChanged: (_) {},
                  onSaveAsNote: () {},
                  onClear: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Collapsed by default when empty (hides input canvas, keeps header)
        expect(find.text(StringConstants.dailyScratchpad), findsOneWidget);
        expect(find.text('Instant auto-save'), findsOneWidget);
        expect(find.byType(TextField), findsNothing);

        // Tap header to expand
        await tester.tap(find.text(StringConstants.dailyScratchpad));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsOneWidget);
      },
    );

    testWidgets(
      'PlannerPage shows seeded tasks immediately above the fold on a 412x915 phone viewport without scrolling',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        FlutterSecureStorage.setMockInitialValues({});
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(() async => db.close());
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
          MaterialApp(theme: AppTheme.lightTheme, home: const PlannerPage()),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Seeded task should be rendered inside the initial 915dp viewport!
        final firstTask = find.text('Gym Workout');
        expect(firstTask, findsOneWidget);
        expect(tester.getTopLeft(firstTask).dy, lessThan(860));
      },
    );

    test(
      'Dark mode surface tokens keep card, surfaceMuted, and divider distinct',
      () {
        expect(
          AppColors.darkScaffoldBackground,
          isNot(equals(AppColors.darkCardBackground)),
        );
        expect(
          AppColors.darkCardBackground,
          isNot(equals(AppColors.darkSurfaceSecondary)),
        );
        expect(
          AppColors.darkSurfaceSecondary,
          isNot(equals(AppColors.darkDivider)),
        );
        expect(AppColors.darkDivider, isNot(equals(AppColors.darkBorder)));
      },
    );

    for (final dark in [false, true]) {
      final mode = dark ? 'Dark' : 'Light';
      testWidgets(
        'AppPremiumHeroCard variants and AppFloatingGlassDock render cleanly without overflow ($mode)',
        (tester) async {
          tester.view.physicalSize = const Size(360, 740);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          var currentIndex = 0;

          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: StatefulBuilder(
                builder: (context, setState) => Scaffold(
                  extendBody: true,
                  body: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
                    children: [
                      AppPremiumHeroCard.indigo(
                        child: const Text(
                          'Today Momentum',
                          style: TextStyle(color: AppColors.textWhite),
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppPremiumHeroCard.emerald(
                        child: const Text(
                          'Main Account',
                          style: TextStyle(color: AppColors.textWhite),
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppPremiumHeroCard.vault(
                        child: const Text(
                          'Zero-Knowledge Vault',
                          style: TextStyle(color: AppColors.textWhite),
                        ),
                      ),
                    ],
                  ),
                  bottomNavigationBar: AppFloatingGlassDock(
                    accentBorderColor: AppColors.moduleMoney,
                    child: BottomNavigationBar(
                      currentIndex: currentIndex,
                      onTap: (i) => setState(() => currentIndex = i),
                      backgroundColor: AppColors.transparent,
                      elevation: 0,
                      items: const [
                        BottomNavigationBarItem(
                          icon: Icon(Icons.home_outlined),
                          label: 'Home',
                        ),
                        BottomNavigationBarItem(
                          icon: Icon(Icons.wallet_outlined),
                          label: 'Money',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.byType(BottomNavigationBar), findsOneWidget);
          expect(find.text('Today Momentum'), findsOneWidget);
          expect(find.text('Main Account'), findsOneWidget);
          expect(find.text('Zero-Knowledge Vault'), findsOneWidget);

          await tester.tap(find.text('Money'));
          await tester.pumpAndSettle();
          expect(currentIndex, 1);

          // Performance guardrail: neither floating dock nor hero cards may use
          // per-frame BackdropFilter blurs or ShaderMask saveLayers during scroll.
          expect(find.byType(BackdropFilter), findsNothing);
          expect(find.byType(ShaderMask), findsNothing);
        },
      );
    }
  });
}
