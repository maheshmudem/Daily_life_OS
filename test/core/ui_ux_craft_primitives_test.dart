import 'package:daily_life_os/config/theme/app_colors.dart';
import 'package:daily_life_os/config/theme/app_theme.dart';
import 'package:daily_life_os/core/widgets/app_inset_group.dart';
import 'package:daily_life_os/core/widgets/app_select_field.dart';
import 'package:daily_life_os/core/widgets/app_text_field.dart';
import 'package:daily_life_os/core/widgets/search_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('V2.0 UI/UX Craft Primitives — Light & Dark Verification', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'Dark' : 'Light';
      testWidgets(
        'AppSelectField opens thumb-zone bottom sheet and updates selected value ($mode)',
        (tester) async {
          String selected = 'savings';
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => Padding(
                    padding: const EdgeInsets.all(16),
                    child: AppSelectField<String>(
                      label: 'Account type',
                      value: selected,
                      options: const [
                        AppSelectOption(
                          value: 'savings',
                          label: 'HDFC Savings',
                          subtitle: 'Bank Account',
                          trailingText: '₹85,000',
                          icon: Icons.account_balance_outlined,
                          tintColor: AppColors.moduleMoney,
                        ),
                        AppSelectOption(
                          value: 'cash',
                          label: 'Cash Wallet',
                          subtitle: 'Cash',
                          trailingText: '₹4,500',
                          icon: Icons.payments_outlined,
                          tintColor: AppColors.primary,
                        ),
                      ],
                      onChanged: (v) => setState(() => selected = v),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Account type'), findsOneWidget);
          expect(find.text('HDFC Savings'), findsOneWidget);

          await tester.tap(find.text('HDFC Savings'));
          await tester.pumpAndSettle();

          expect(find.text('Cash Wallet'), findsOneWidget);
          await tester.tap(find.text('Cash Wallet'));
          await tester.pumpAndSettle();

          expect(selected, 'cash');
          expect(find.text('Cash Wallet'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'AppInsetGroup, AppTextField, and SearchBarWidget render cleanly and clear input',
      (tester) async {
        final fieldCtrl = TextEditingController(text: 'Initial');
        final searchCtrl = TextEditingController();
        addTearDown(fieldCtrl.dispose);
        addTearDown(searchCtrl.dispose);

        String lastQuery = '';
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SearchBarWidget(
                    controller: searchCtrl,
                    hintText: 'Search workspace...',
                    debounceDuration: Duration.zero,
                    onChanged: (q) => lastQuery = q,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: fieldCtrl,
                    label: 'Merchant',
                    hint: 'e.g. Swiggy',
                    showExternalLabel: true,
                  ),
                  const SizedBox(height: 12),
                  const AppInsetGroup(
                    children: [
                      AppInsetRow(
                        icon: Icons.wb_sunny_outlined,
                        title: 'Morning Kickoff',
                        subtitle: 'Set energy & Top 3',
                        showChevron: true,
                      ),
                      AppInsetRow(
                        icon: Icons.auto_graph_rounded,
                        title: 'Weekly Review',
                        subtitle: 'Pulse & Insights',
                        showChevron: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextField, 'Search workspace...'),
          'rent',
        );
        await tester.pumpAndSettle();
        expect(lastQuery, 'rent');

        // Tap clear button on search bar
        await tester.tap(find.byIcon(Icons.cancel_rounded).first);
        await tester.pumpAndSettle();
        expect(lastQuery, '');

        expect(find.text('Morning Kickoff'), findsOneWidget);
        expect(find.text('Weekly Review'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
