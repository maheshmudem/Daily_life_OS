import 'package:daily_life_os/features/planner/domain/entities/planner_item_entity.dart';
import 'package:daily_life_os/features/planner/domain/services/smart_day_scheduler.dart';
import 'package:daily_life_os/features/today_hub/domain/entities/timeline_item_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const scheduler = SmartDayScheduler();
  final fixedNow = DateTime(2026, 12, 29, 8, 0);

  PlannerItemEntity makeTask(
    int id,
    String title, {
    String priority = 'medium',
    String category = 'Work',
    String date = '2026-12-29',
  }) => PlannerItemEntity(
    id: id,
    title: title,
    date: date,
    category: category,
    colorValue: 0xFFF59E0B,
    iconCodePoint: 0,
    isDone: false,
    notes: '',
    priority: priority,
  );

  group('SmartDayScheduler — Energy-Aware Auto-Scheduling', () {
    test('respects existing occupied timeline slots without overlap', () {
      final existing = [
        const TimelineItemEntity(
          id: 1,
          time: '08:00 AM',
          title: 'Standup',
          category: 'Work',
          colorValue: 0xFF4F46E5,
          iconCodePoint: 0,
          isDone: false,
          action: 'Start',
          date: '2026-12-29',
        ),
      ];
      final proposal = scheduler.buildProposal(
        allTasks: [
          makeTask(1, 'Deep Spec', priority: 'urgent'),
          makeTask(2, 'Pay Rent', priority: 'high', category: 'Finance'),
        ],
        existingTimeline: existing,
        energyLevel: DailyEnergyLevel.high,
        now: fixedNow,
      );

      expect(proposal.scheduledSlots.length, 2);
      // 08:00-08:45 is occupied, so first scheduled slot must start >= 08:45
      expect(
        proposal.scheduledSlots.first.startTime24.compareTo('08:45'),
        greaterThanOrEqualTo(0),
      );
    });

    test(
      'low energy mode caps day at 3 essentials and defers remaining backlog',
      () {
        final tasks = [
          makeTask(1, 'Urgent Fix', priority: 'urgent'),
          makeTask(2, 'Overdue Bill', priority: 'high', date: '2026-12-26'),
          makeTask(3, 'Gym', priority: 'medium', category: 'Health'),
          makeTask(4, 'Tidy Desk', priority: 'low', category: 'Personal'),
          makeTask(5, 'Read Docs', priority: 'low', category: 'Work'),
        ];
        final proposal = scheduler.buildProposal(
          allTasks: tasks,
          energyLevel: DailyEnergyLevel.low,
          now: fixedNow,
        );

        expect(proposal.scheduledSlots.length, 3);
        expect(proposal.deferredTasks.length, 2);
        expect(
          proposal.scheduledSlots.map((s) => s.task.title),
          containsAll(['Urgent Fix', 'Overdue Bill']),
        );
      },
    );
  });
}
