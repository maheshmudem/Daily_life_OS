import 'package:daily_life_os/features/money/domain/entities/money_category.dart';
import 'package:daily_life_os/features/money/domain/services/bank_sms_transaction_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const parser = BankSmsTransactionParser();

  group('BankSmsTransactionParser — Real-World UPI, Bank & Card Alerts', () {
    test('parses HDFC UPI debit alert with messy slash path', () {
      const sms =
          'Rs. 849.00 debited from A/c XX4321 on 29-12-26 to UPI/DR/429812/SWIGGY INSTAMART/OKAXIS. Avl Bal Rs 42,100.';
      final res = parser.parse(sms);
      expect(res, isNotNull);
      expect(res!.amount, 849.0);
      expect(res.isIncome, isFalse);
      expect(res.paymentMode, 'UPI');
      expect(res.merchantTitle, 'Swiggy Instamart');
      expect(res.categoryKey, MoneyCategory.food.key);
      expect(res.parsedDate, DateTime(2026, 12, 29));
    });

    test('parses SBI credit / salary alert as income', () {
      const sms =
          'Dear Customer, Your A/c X1234 is credited by INR 65,000.00 on 01-Dec-2026 towards Monthly Salary Payroll. Ref 99812.';
      final res = parser.parse(sms);
      expect(res, isNotNull);
      expect(res!.amount, 65000.0);
      expect(res.isIncome, isTrue);
      expect(res.paymentMode, 'Bank');
      expect(res.categoryKey, MoneyCategory.salary.key);
      expect(res.parsedDate, DateTime(2026, 12, 1));
    });

    test('parses credit card POS alert cleanly and normalizes merchant', () {
      const sms =
          'Spent ₹1,250.50 on HDFC Credit Card XX9087 at POS 4321 STARBUCKS INDIA PVT LTD on 28/12/2026.';
      final res = parser.parse(sms);
      expect(res, isNotNull);
      expect(res!.amount, 1250.5);
      expect(res.isIncome, isFalse);
      expect(res.paymentMode, 'Card');
      expect(res.merchantTitle, 'Starbucks');
      expect(res.categoryKey, MoneyCategory.food.key);
    });

    test('parses international Revolut / Apple Pay USD alert', () {
      const sms =
          'You paid \$18.40 at UBER TRIP using Apple Pay on 29-12-2026.';
      final res = parser.parse(sms);
      expect(res, isNotNull);
      expect(res!.amount, 18.4);
      expect(res.isIncome, isFalse);
      expect(res.paymentMode, 'Card');
      expect(res.categoryKey, MoneyCategory.transport.key);
    });

    test('applies learned MerchantRules over heuristic defaults', () {
      const sms =
          'Rs. 499 debited via UPI to VPA cloudhost@okicici on 29-12-26';
      final rules = {
        'cloudhost': const MerchantRuleMemory(
          normalizedMerchant: 'cloudhost',
          displayTitle: 'CloudHost Pro',
          categoryKey: 'bills',
          defaultMode: 'Card',
          usageCount: 3,
        ),
      };
      final res = parser.parse(sms, learnedRules: rules);
      expect(res, isNotNull);
      expect(res!.matchedLearnedRule, isTrue);
      expect(res.merchantTitle, 'CloudHost Pro');
      expect(res.categoryKey, 'bills');
      expect(res.paymentMode, 'Card');
    });

    test('rejects OTP codes and promotional spam with zero false positives', () {
      expect(
        parser.parse(
          'Your OTP is 482910 for Rs. 5000 transaction at Amazon. Do not share with anyone.',
        ),
        isNull,
      );
      expect(
        parser.parse(
          'Pre-approved loan offer up to Rs. 5,00,000! Apply now for instant approval.',
        ),
        isNull,
      );
      expect(
        parser.parse('Win up to ₹10,000 cashback offer on UPI payments today!'),
        isNull,
      );
      expect(parser.parse('Just a normal note about groceries'), isNull);
    });
  });
}
