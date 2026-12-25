import 'package:daily_life_os/config/theme/app_colors.dart';
import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/widgets/app_bento_card.dart';
import 'package:daily_life_os/core/widgets/app_cross_link_chip.dart';
import 'package:daily_life_os/core/widgets/app_mini_sparkline.dart';
import 'package:daily_life_os/core/widgets/app_pulse_gauge.dart';
import 'package:daily_life_os/core/widgets/app_segmented_control.dart';
import 'package:daily_life_os/core/widgets/app_swipe_action_row.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Flagship Reusable Custom Widgets Suite', () {
    testWidgets(
      'AppBentoCard, AppPulseGauge, AppMiniSparkline, AppSegmentedControl & AppCrossLinkChip render on 320px @ 1.25x scale in Light & Dark modes',
      (tester) async {
        tester.view.physicalSize = const Size(320, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var selectedTab = 'today';
        var chipTapped = false;

        for (final theme in [AppTheme.lightTheme, AppTheme.darkTheme]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.25)),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      StatefulBuilder(
                        builder: (context, setLocal) =>
                            AppSegmentedControl<String>(
                              selected: selectedTab,
                              onChanged: (next) =>
                                  setLocal(() => selectedTab = next),
                              options: const [
                                AppSegmentOption(
                                  value: 'today',
                                  label: 'Today',
                                  badge: '4',
                                ),
                                AppSegmentOption(
                                  value: 'week',
                                  label: 'This Week',
                                  badge: '12',
                                ),
                              ],
                            ),
                      ),
                      const SizedBox(height: 12),
                      AppBentoCard(
                        title: 'Daily Life Pulse',
                        subtitle: 'Balanced across 4 vectors',
                        leadingIcon: Icons.insights_rounded,
                        showAccentWash: true,
                        trailing: const AppMiniSparkline(
                          values: [0.3, 0.5, 0.7, 0.6, 0.85, 0.9, 1.0],
                        ),
                        child: Row(
                          children: [
                            const AppPulseGauge(
                              score: 88,
                              size: 80,
                              segments: [
                                PulseVectorSegment(
                                  label: 'Habits',
                                  progress: 0.9,
                                  color: AppColors.primary,
                                ),
                                PulseVectorSegment(
                                  label: 'Focus',
                                  progress: 0.8,
                                  color: AppColors.moduleTime,
                                ),
                                PulseVectorSegment(
                                  label: 'Money',
                                  progress: 0.95,
                                  color: AppColors.moduleMoney,
                                ),
                                PulseVectorSegment(
                                  label: 'Vault',
                                  progress: 0.85,
                                  color: AppColors.moduleVault,
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppCrossLinkChip(
                                icon: Icons.payments_outlined,
                                label: 'Log payment',
                                emphasized: true,
                                onTap: () => chipTapped = true,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('88'), findsOneWidget);
        }

        await tester.tap(find.text('This Week'));
        await tester.pumpAndSettle();
        expect(selectedTab, 'week');

        await tester.tap(find.text('Log payment'));
        await tester.pump();
        expect(chipTapped, isTrue);
      },
    );

    testWidgets(
      'AppSwipeActionRow triggers right and left callbacks past drag threshold and rebounds cleanly',
      (tester) async {
        var completed = 0;
        var snoozed = 0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 340,
                  child: AppSwipeActionRow(
                    onSwipeRight: () => completed++,
                    onSwipeLeft: () => snoozed++,
                    child: Container(
                      height: 56,
                      alignment: Alignment.center,
                      child: const AppText('Swipeable Task'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.drag(find.text('Swipeable Task'), const Offset(120, 0));
        await tester.pumpAndSettle();
        expect(completed, 1);

        await tester.drag(find.text('Swipeable Task'), const Offset(-120, 0));
        await tester.pumpAndSettle();
        expect(snoozed, 1);
      },
    );
  });
}
