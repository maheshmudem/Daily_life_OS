import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/widgets/app_pulse_gauge.dart';
import '../../../money/domain/entities/subscription_entity.dart';
import '../../../money/domain/usecases/get_transactions_and_budget_usecase.dart';
import '../../../planner/domain/entities/planner_item_entity.dart';
import '../../../vault/domain/entities/vault_item_entity.dart';
import '../entities/habit_entity.dart';
import '../entities/timeline_item_entity.dart';

enum LifePulseActionKind {
  playRoutine,
  openPlanner,
  openMoney,
  openVault,
  openContext,
}

@immutable
class LifePulseInsight {
  final String title;
  final String subtitle;
  final String actionLabel;
  final LifePulseActionKind actionKind;
  final IconData icon;
  final Color accentColor;

  const LifePulseInsight({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionKind,
    required this.icon,
    required this.accentColor,
  });
}

enum CrossModuleSignalSource { planner, subscription, vault }

@immutable
class CrossModuleSignal {
  final String id;
  final CrossModuleSignalSource source;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final int? plannerItemId;
  final double? detectedBillAmount;
  final bool isUrgent;

  const CrossModuleSignal({
    required this.id,
    required this.source,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.plannerItemId,
    this.detectedBillAmount,
    this.isUrgent = false,
  });
}

@immutable
class LifePulseSnapshot {
  final int score;
  final String statusHeadline;
  final List<PulseVectorSegment> vectors;
  final int streakShieldsAvailable;
  final bool isShieldActiveToday;
  final List<double> sevenDayHabitTrend;
  final List<LifePulseInsight> insights;
  final List<CrossModuleSignal> crossModuleSignals;

  const LifePulseSnapshot({
    required this.score,
    required this.statusHeadline,
    required this.vectors,
    required this.streakShieldsAvailable,
    required this.isShieldActiveToday,
    required this.sevenDayHabitTrend,
    required this.insights,
    required this.crossModuleSignals,
  });
}

/// Synthesizes Habits, Timeline, Planner tasks, Safe-to-Spend velocity,
/// Subscriptions, and Vault document expiries into one unified Daily Life Pulse.
class LifePulseEngine {
  const LifePulseEngine();

  static final RegExp _billKeywordRegex = RegExp(
    r'\b(bill|rent|emi|electricity|water|wifi|internet|broadband|recharge|insurance|fee|dues|payment|pay)\b',
    caseSensitive: false,
  );

  static final RegExp _currencyAmountRegex = RegExp(
    r'(?:[₹$€£]\s*(\d+(?:,\d{3})*(?:\.\d{1,2})?))|(?:(\d{2,6}(?:\.\d{1,2})?)\s*(?:rs|inr|usd|\₹)?)',
    caseSensitive: false,
  );

  /// Extracts a payable amount when [title] or [notes] looks like a bill reminder.
  static double? detectBillAmount(String title, [String notes = '']) {
    final combined = '$title $notes';
    if (!_billKeywordRegex.hasMatch(combined)) return null;
    final match = _currencyAmountRegex.firstMatch(combined);
    if (match == null) return null;
    final raw = (match.group(1) ?? match.group(2) ?? '').replaceAll(',', '');
    final parsed = double.tryParse(raw);
    if (parsed == null || parsed <= 0 || parsed > 10000000) return null;
    return parsed;
  }

  LifePulseSnapshot compute({
    required List<HabitEntity> habits,
    required List<TimelineItemEntity> timelineItems,
    List<PlannerItemEntity> todayPlannerItems = const [],
    DailySpendSnapshot? spend,
    List<SubscriptionEntity> subscriptions = const [],
    List<VaultDocumentEntity> vaultDocuments = const [],
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final todayIso = _isoDate(refNow);

    // 1. Habits Vitality (30%) + Resilient Streak Shields
    final activeHabitsCount = habits.length;
    final doneOrShieldedHabits = habits
        .where((h) => h.isDoneToday || h.isSkippedToday)
        .length;
    final habitProgress = activeHabitsCount == 0
        ? 0.85
        : (doneOrShieldedHabits / activeHabitsCount).clamp(0.0, 1.0);

    final maxStreak = habits.fold<int>(
      0,
      (best, h) => h.streakDays > best ? h.streakDays : best,
    );
    final totalCompletedDays = habits.fold<int>(
      0,
      (sum, h) => sum + h.completedDates.length + h.streakDays,
    );
    final shieldsEarned = ((totalCompletedDays ~/ 7) + (maxStreak > 0 ? 1 : 0))
        .clamp(0, 5);
    final anySkippedToday = habits.any((h) => h.isSkippedToday);

    // 7-day habit completion trend for sparkline
    final sevenDayTrend = <double>[];
    for (var offset = 6; offset >= 0; offset--) {
      final dayIso = _isoDate(refNow.subtract(Duration(days: offset)));
      if (habits.isEmpty) {
        sevenDayTrend.add(0.5);
      } else {
        final completedOnDay = habits.where((h) {
          if (offset == 0 && h.isDoneToday) return true;
          return h.completedDates.contains(dayIso);
        }).length;
        sevenDayTrend.add((completedOnDay / habits.length).clamp(0.0, 1.0));
      }
    }

    // 2. Schedule & Focus Output (30%) — merges Timeline + today's Planner tasks
    final pendingPlanner = todayPlannerItems.where((p) => !p.isDone).toList();
    final totalScheduleItems = timelineItems.length + todayPlannerItems.length;
    final completedScheduleItems =
        timelineItems.where((t) => t.isDone).length +
        todayPlannerItems.where((p) => p.isDone).length;
    final scheduleProgress = totalScheduleItems == 0
        ? 0.85
        : (completedScheduleItems / totalScheduleItems).clamp(0.0, 1.0);

    // 3. Financial Safe-Spend Velocity (25%)
    double spendDiscipline = 0.88;
    if (spend != null && spend.dailySafeLimit > 0) {
      final ratio = spend.spentToday / spend.dailySafeLimit;
      if (ratio <= 0.75) {
        spendDiscipline = 1.0;
      } else if (ratio <= 1.0) {
        spendDiscipline = 0.82;
      } else if (ratio <= 1.35) {
        spendDiscipline = 0.52;
      } else {
        spendDiscipline = 0.28;
      }
    }

    // 4. Renewals & Vault Hygiene (15%)
    final renewingSoon = <SubscriptionEntity>[];
    for (final sub in subscriptions) {
      final parsed = DateTime.tryParse(sub.renewalDate);
      if (parsed == null) continue;
      final daysUntil = DateTime(
        parsed.year,
        parsed.month,
        parsed.day,
      ).difference(DateTime(refNow.year, refNow.month, refNow.day)).inDays;
      if (daysUntil >= 0 && daysUntil <= 3) {
        renewingSoon.add(sub);
      }
    }
    final expiringDocs = vaultDocuments.where((d) => d.isExpiringSoon).toList();
    final hygieneDeductions =
        (renewingSoon.where((s) => s.autoKillEnabled).length * 0.15) +
        (expiringDocs.where((d) => !d.hasReminder).length * 0.18);
    final hygieneProgress = (1.0 - hygieneDeductions).clamp(0.35, 1.0);

    final composite =
        ((habitProgress * 30) +
                (scheduleProgress * 30) +
                (spendDiscipline * 25) +
                (hygieneProgress * 15))
            .round()
            .clamp(0, 100);

    final vectors = <PulseVectorSegment>[
      PulseVectorSegment(
        label: 'Habits',
        progress: habitProgress,
        color: AppColors.primary,
      ),
      PulseVectorSegment(
        label: 'Schedule',
        progress: scheduleProgress,
        color: AppColors.moduleTime,
      ),
      PulseVectorSegment(
        label: 'Budget',
        progress: spendDiscipline,
        color: AppColors.moduleMoney,
      ),
      PulseVectorSegment(
        label: 'Protection',
        progress: hygieneProgress,
        color: AppColors.moduleVault,
      ),
    ];

    // Build Cross-Module Unified Signals
    final signals = <CrossModuleSignal>[];
    for (final task in pendingPlanner.take(4)) {
      final isOverdue = task.date.compareTo(todayIso) < 0;
      final billAmount = detectBillAmount(task.title, task.notes);
      final whenLabel = isOverdue
          ? 'Overdue · ${task.category}'
          : '${task.startTime ?? "Today"} · ${task.category}';
      signals.add(
        CrossModuleSignal(
          id: 'planner_${task.id}',
          source: CrossModuleSignalSource.planner,
          title: task.title,
          subtitle: whenLabel,
          icon: billAmount != null
              ? Icons.receipt_long_rounded
              : Icons.task_alt_rounded,
          accentColor: isOverdue ? AppColors.error : AppColors.moduleTime,
          plannerItemId: task.id,
          detectedBillAmount: billAmount,
          isUrgent: isOverdue || task.priority == 'urgent',
        ),
      );
    }

    for (final sub in renewingSoon.take(2)) {
      signals.add(
        CrossModuleSignal(
          id: 'sub_${sub.id}',
          source: CrossModuleSignalSource.subscription,
          title: '${sub.name} renewal',
          subtitle:
              '${CurrencyUtils.format(sub.amount, decimals: 0)} · ${sub.renewalLabel}',
          icon: Icons.autorenew_rounded,
          accentColor: AppColors.moduleMoney,
          detectedBillAmount: sub.amount,
          isUrgent: sub.autoKillEnabled,
        ),
      );
    }

    for (final doc in expiringDocs.take(2)) {
      signals.add(
        CrossModuleSignal(
          id: 'vault_doc_${doc.id}',
          source: CrossModuleSignalSource.vault,
          title: doc.title,
          subtitle: 'Expires ${doc.expiry} · ${doc.category}',
          icon: Icons.verified_user_outlined,
          accentColor: AppColors.moduleVault,
        ),
      );
    }

    // Build Smart Behavioral Correlations & Next Best Actions
    final insights = <LifePulseInsight>[];
    final pendingHabitsCount = habits
        .where((h) => !h.isDoneToday && !h.isSkippedToday)
        .length;

    if (renewingSoon.isNotEmpty) {
      final firstSub = renewingSoon.first;
      insights.add(
        LifePulseInsight(
          title: '${firstSub.name} renews soon',
          subtitle:
              '${CurrencyUtils.format(firstSub.amount, decimals: 0)} scheduled — review before billing.',
          actionLabel: 'Review bill',
          actionKind: LifePulseActionKind.openMoney,
          icon: Icons.credit_card_rounded,
          accentColor: AppColors.moduleMoney,
        ),
      );
    }

    if (pendingHabitsCount > 0) {
      insights.add(
        LifePulseInsight(
          title:
              '$pendingHabitsCount routine step${pendingHabitsCount == 1 ? "" : "s"} ready',
          subtitle: shieldsEarned > 0
              ? 'Guided player ready · $shieldsEarned streak shield${shieldsEarned == 1 ? "" : "s"} active.'
              : 'Step through your daily habits in one focused flow.',
          actionLabel: 'Start routine',
          actionKind: LifePulseActionKind.playRoutine,
          icon: Icons.play_circle_outline_rounded,
          accentColor: AppColors.primary,
        ),
      );
    }

    if (spend != null &&
        spend.dailySafeLimit > 0 &&
        spend.spentToday <= spend.dailySafeLimit) {
      final savedToday = (spend.dailySafeLimit - spend.spentToday).clamp(
        0.0,
        spend.dailySafeLimit,
      );
      insights.add(
        LifePulseInsight(
          title:
              '${CurrencyUtils.format(savedToday, decimals: 0)} left in safe spend',
          subtitle: 'Your daily spending pace is on track for this month.',
          actionLabel: 'View money',
          actionKind: LifePulseActionKind.openMoney,
          icon: Icons.trending_up_rounded,
          accentColor: AppColors.moduleMoney,
        ),
      );
    }

    if (expiringDocs.isNotEmpty) {
      insights.add(
        LifePulseInsight(
          title: '${expiringDocs.first.title} expiring soon',
          subtitle: 'Stored in Warranty Locker (${expiringDocs.first.expiry}).',
          actionLabel: 'Open vault',
          actionKind: LifePulseActionKind.openVault,
          icon: Icons.shield_outlined,
          accentColor: AppColors.moduleVault,
        ),
      );
    }

    if (insights.isEmpty) {
      insights.add(
        const LifePulseInsight(
          title: 'All daily systems balanced',
          subtitle: 'Open Context Mode before heading out for errands or work.',
          actionLabel: 'Context mode',
          actionKind: LifePulseActionKind.openContext,
          icon: Icons.explore_outlined,
          accentColor: AppColors.primary,
        ),
      );
    }

    final statusHeadline = composite >= 82
        ? 'Strong rhythm across habits, time, and budget'
        : composite >= 58
        ? 'Steady progress — focus on your next priority block'
        : 'Light start — launch a 2-minute routine to build momentum';

    return LifePulseSnapshot(
      score: composite,
      statusHeadline: statusHeadline,
      vectors: vectors,
      streakShieldsAvailable: shieldsEarned,
      isShieldActiveToday: anySkippedToday,
      sevenDayHabitTrend: sevenDayTrend,
      insights: insights,
      crossModuleSignals: signals,
    );
  }

  static String _isoDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}-'
      '${dt.day.toString().padLeft(2, '0')}';
}
