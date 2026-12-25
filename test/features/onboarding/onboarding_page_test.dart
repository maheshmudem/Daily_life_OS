import 'package:daily_life_os/features/onboarding/data/onboarding_preferences.dart';
import 'package:daily_life_os/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('4-step onboarding walks from identity to Start clean choice', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OnboardingPage()));
    await tester.pumpAndSettle();

    expect(find.text('What should we call you?'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('onboarding_name_input')),
      'Mahesh',
    );
    await tester.pumpAndSettle();
    expect(find.text('M'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_primary_button')));
    await tester.pumpAndSettle();

    expect(find.text('Set your currency and budget'), findsOneWidget);
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('onboarding_primary_button')));
    await tester.pumpAndSettle();

    expect(find.text('Your data stays yours'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_primary_button')));
    await tester.pumpAndSettle();

    expect(find.text('How would you like to start?'), findsOneWidget);
    expect(find.byKey(const Key('onboarding_mode_clean')), findsOneWidget);
    expect(find.byKey(const Key('onboarding_mode_sample')), findsOneWidget);
  });

  test('OnboardingPreferences persists completion and start mode', () async {
    expect(await OnboardingPreferences.isCompleted(), isFalse);
    await OnboardingPreferences.markCompleted(startMode: 'clean');
    expect(await OnboardingPreferences.isCompleted(), isTrue);
    await OnboardingPreferences.reset();
    expect(await OnboardingPreferences.isCompleted(), isFalse);
  });
}
