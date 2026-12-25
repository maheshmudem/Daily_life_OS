import 'package:daily_life_os/core/calendar/ics_exporter.dart';
import 'package:daily_life_os/core/notifications/notification_service.dart';
import 'package:daily_life_os/core/services/hardware_capture_service.dart';
import 'package:daily_life_os/features/money/domain/entities/transaction_entity.dart';
import 'package:daily_life_os/features/money/domain/services/financial_statement_exporter.dart';
import 'package:daily_life_os/features/planner/domain/entities/planner_item_entity.dart';
import 'package:daily_life_os/features/vault/domain/services/vault_totp_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PlatformCapabilityGuard (Section 3C matrix)', () {
    const guard = PlatformCapabilityGuard();

    test('OCR is supported on Android/iOS and falls back on Web/Windows', () {
      expect(
        guard
            .check(
              CaptureCapability.ocr,
              isWebOverride: false,
              platformOverride: TargetPlatform.android,
            )
            .availability,
        CapabilityAvailability.supported,
      );
      expect(
        guard
            .check(
              CaptureCapability.ocr,
              isWebOverride: true,
              platformOverride: TargetPlatform.android,
            )
            .availability,
        CapabilityAvailability.manualFallback,
      );
      expect(
        guard
            .check(
              CaptureCapability.ocr,
              isWebOverride: false,
              platformOverride: TargetPlatform.windows,
            )
            .availability,
        CapabilityAvailability.manualFallback,
      );
    });

    test('permission denied copy stays warm and actionable', () {
      expect(
        guard.permissionDeniedMessage(CaptureCapability.speechToText),
        contains('type your note'),
      );
      expect(
        guard.permissionDeniedMessage(CaptureCapability.ocr),
        contains('Camera permission'),
      );
    });
  });

  test('ReceiptTextParser extracts vendor, grand total, and date', () {
    const parser = ReceiptTextParser();
    final res = parser.parse('''
FreshMart Superstore
Date: 2026-12-25
Milk   ₹65.00
Grand Total: ₹1,245.50
Thank you!
''');
    expect(res.detectedVendor, 'FreshMart Superstore');
    expect(res.detectedAmount, closeTo(1245.50, 0.001));
    expect(res.detectedDateIso, '2026-12-25');
  });

  test('IcsExporter generates valid RFC 5545 VCALENDAR with RRULE', () {
    final ics = IcsExporter.export(const [
      PlannerItemEntity(
        id: 7,
        title: 'Water plants',
        date: '2026-12-25',
        startTime: '08:30',
        category: 'Home',
        colorValue: 0xFF10B981,
        iconCodePoint: 0xe532,
        isDone: false,
        notes: '',
        repeatType: 'daily',
      ),
    ], now: DateTime.utc(2026, 12, 25, 0, 0));

    expect(ics, contains('BEGIN:VCALENDAR'));
    expect(ics, contains('SUMMARY:Water plants'));
    expect(ics, contains('RRULE:FREQ=DAILY'));
    expect(ics, contains('END:VCALENDAR'));
  });

  test('NotificationActionEvent resolves payload prefix to tab index', () {
    expect(
      const NotificationActionEvent(payload: 'planner:12').targetTabIndex,
      1,
    );
    expect(
      const NotificationActionEvent(payload: 'money:sub').targetTabIndex,
      2,
    );
    expect(const NotificationActionEvent(payload: 'vault:1').targetTabIndex, 4);
  });

  test('VaultTotpService matches RFC 6238 SHA-1 test vector', () {
    // Base32("12345678901234567890") = GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ
    final code = VaultTotpService.generateCode(
      'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
      time: DateTime.fromMillisecondsSinceEpoch(59 * 1000, isUtc: true),
      digits: 8,
    );
    expect(code, '94287082');
    expect(VaultTotpService.secondsRemaining(), inInclusiveRange(1, 30));
  });

  test('FinancialStatementExporter builds escaped CSV and summary', () {
    final sample = [
      const TransactionEntity(
        id: 1,
        title: 'Salary, Dec',
        category: 'salary',
        amount: 50000,
        mode: 'Bank',
        iconCodePoint: 0xe532,
        date: '2026-12-01T09:00:00',
        type: 'income',
      ),
      const TransactionEntity(
        id: 2,
        title: 'Groceries',
        category: 'food',
        amount: 2500,
        mode: 'UPI',
        iconCodePoint: 0xe532,
        date: '2026-12-05T18:00:00',
        type: 'expense',
      ),
    ];
    final csv = FinancialStatementExporter.toCsv(sample);
    expect(csv, contains('"Salary, Dec"'));
    final report = FinancialStatementExporter.toSummaryReport(
      monthLabel: 'Dec 2026',
      transactions: sample,
    );
    expect(report, contains('Top Categories:'));
    expect(report, contains('food'));
  });
}
