import 'package:daily_life_os/features/money/domain/entities/transaction_entity.dart';
import 'package:daily_life_os/features/planner/domain/entities/planner_item_entity.dart';
import 'package:daily_life_os/features/today_hub/domain/entities/habit_entity.dart';
import 'package:daily_life_os/features/today_hub/domain/services/weekly_life_review_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = WeeklyLifeReviewEngine();
  final fixedNow = DateTime(2026, 12, 29, 14, 0);

  group('WeeklyLifeReviewEngine — Micro-Leakage & Cross-Domain Insights', () {
    test(
      'detects frequent small UPI micro-spend leakages and formats Markdown note',
      () {
        final txs = [
          for (var i = 0; i < 4; i++)
            TransactionEntity(
              id: i + 1,
              title: 'Coffee #$i',
              category: 'food',
              amount: 220,
              mode: 'UPI',
              iconCodePoint: 0,
              date: DateTime(2026, 12, 25 + (i % 4)).toIso8601String(),
              type: 'expense',
            ),
        ];
        final habits = [
          const HabitEntity(
            id: 1,
            title: 'Drink 3L Water',
            iconCodePoint: 0,
            colorValue: 0xFF4F46E5,
            streakDays: 14,
            isDoneToday: true,
            createdAt: '2026-12-01',
            completedDates: [
              '2026-12-23',
              '2026-12-24',
              '2026-12-25',
              '2026-12-26',
              '2026-12-27',
              '2026-12-28',
              '2026-12-29',
            ],
          ),
        ];
        final tasks = [
          const PlannerItemEntity(
            id: 1,
            title: 'Ship V2.0',
            date: '2026-12-29',
            category: 'Work',
            colorValue: 0xFFF59E0B,
            iconCodePoint: 0,
            isDone: true,
            notes: '',
          ),
        ];

        final snap = engine.compute(
          habits: habits,
          transactions: txs,
          plannerItems: tasks,
          now: fixedNow,
        );

        expect(snap.microLeakages.length, 1);
        expect(snap.microLeakages.first.transactionCount, 4);
        expect(snap.microLeakages.first.totalAmount, 880.0);
        expect(snap.habitConsistencyPct, closeTo(100.0, 0.1));
        expect(snap.strongestHabitTitle, 'Drink 3L Water');

        final md = snap.toMarkdownNote();
        expect(md, contains('Weekly Life Review'));
        expect(md, contains('Micro-Spend Radar'));
        expect(md, contains('[ ]'));
      },
    );
  });
}
