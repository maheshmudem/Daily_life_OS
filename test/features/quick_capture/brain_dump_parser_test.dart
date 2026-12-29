import 'package:daily_life_os/features/money/domain/services/bank_sms_transaction_parser.dart';
import 'package:daily_life_os/features/quick_capture/domain/services/brain_dump_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = BrainDumpParser();

  group('BrainDumpParser — Multi-Intent Natural Language & Ghost Previews', () {
    final fixedNow = DateTime(2026, 12, 29, 10, 0); // Tuesday

    test('splits a 3-intent brain dump into Expense, Reminder, and Note', () {
      const input =
          'Spent 450 on Uber, remind me to pay electricity bill 2400 tomorrow 6pm, and note buy coffee beans @Market';
      final items = parser.parseAll(input, now: fixedNow);

      expect(items.length, 3);

      expect(items[0].kind, BrainDumpItemKind.expense);
      expect(items[0].amount, 450);
      expect(items[0].categoryKey, 'transport');

      expect(items[1].kind, BrainDumpItemKind.reminder);
      expect(items[1].targetDate, DateTime(2026, 12, 30));
      expect(items[1].timeLabel, '06:00 PM');

      expect(items[2].kind, BrainDumpItemKind.note);
      expect(items[2].noteTag, '@Market');
    });

    test('detects Lend & Borrow IOU intents accurately', () {
      final items = parser.parseAll(
        'Lent 500 to Rahul\nBorrowed 1200 from Priya',
        now: fixedNow,
      );
      expect(items.length, 2);

      expect(items[0].kind, BrainDumpItemKind.iou);
      expect(items[0].iouPerson, 'Rahul');
      expect(items[0].amount, 500);
      expect(items[0].iouIsLent, isTrue);

      expect(items[1].kind, BrainDumpItemKind.iou);
      expect(items[1].iouPerson, 'Priya');
      expect(items[1].amount, 1200);
      expect(items[1].iouIsLent, isFalse);
    });

    test(
      'resolves natural relative dates (in 2 hours, in 3 days, next Friday)',
      () {
        final inHours = parser.parseAll(
          'Call dentist in 2 hours',
          now: fixedNow,
        );
        expect(inHours.single.kind, BrainDumpItemKind.reminder);
        expect(inHours.single.timeLabel, '12:00 PM');

        final inDays = parser.parseAll(
          'Renew passport in 3 days',
          now: fixedNow,
        );
        expect(inDays.single.targetDate, DateTime(2027, 1, 1));

        final nextFri = parser.parseAll(
          'Submit report next Friday',
          now: fixedNow,
        );
        expect(nextFri.single.targetDate, DateTime(2027, 1, 1));
      },
    );

    test('applies learned MerchantRules during brain dump parsing', () {
      final rules = {
        'blue tokai': const MerchantRuleMemory(
          normalizedMerchant: 'blue tokai',
          displayTitle: 'Blue Tokai Coffee',
          categoryKey: 'food',
          defaultMode: 'Card',
        ),
      };
      final items = parser.parseAll(
        'Paid 340 at Blue Tokai',
        now: fixedNow,
        learnedRules: rules,
      );
      expect(items.single.kind, BrainDumpItemKind.expense);
      expect(items.single.title, 'Blue Tokai Coffee');
      expect(items.single.categoryKey, 'food');
      expect(items.single.paymentMode, 'Card');
      expect(items.single.matchedLearnedRule, isTrue);
    });

    test('detects pasted bank SMS alert automatically', () {
      const sms =
          'Rs. 599.00 debited from A/c XX8821 via UPI to ZOMATO on 29-12-26.';
      final items = parser.parseAll(sms, now: fixedNow);
      expect(items.length, 1);
      expect(items.single.kind, BrainDumpItemKind.expense);
      expect(items.single.amount, 599.0);
      expect(items.single.title, 'Zomato');
      expect(items.single.categoryKey, 'food');
    });

    test(
      'classifies shorthand UPI / payment clauses as Expense alongside reminders',
      () {
        final items = parser.parseAll(
          'Lunch 340 UPI, call bank tomorrow 5pm',
          now: fixedNow,
        );
        expect(items.length, 2);

        expect(items[0].kind, BrainDumpItemKind.expense);
        expect(items[0].title, 'Lunch');
        expect(items[0].amount, 340);
        expect(items[0].categoryKey, 'food');
        expect(items[0].paymentMode, 'UPI');

        expect(items[1].kind, BrainDumpItemKind.reminder);
        expect(items[1].targetDate, DateTime(2026, 12, 30));
        expect(items[1].timeLabel, '05:00 PM');
      },
    );
  });
}
