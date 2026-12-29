import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../money/domain/entities/money_category.dart';
import '../../../money/domain/entities/transaction_entity.dart';
import '../../../planner/domain/entities/planner_item_entity.dart';
import '../entities/habit_entity.dart';

@immutable
class MicroSpendLeakage extends Equatable {
  final String categoryKey;
  final String categoryLabel;
  final int transactionCount;
  final double totalAmount;

  const MicroSpendLeakage({
    required this.categoryKey,
    required this.categoryLabel,
    required this.transactionCount,
    required this.totalAmount,
  });

  @override
  List<Object?> get props => [
    categoryKey,
    categoryLabel,
    transactionCount,
    totalAmount,
  ];
}

@immutable
class WeeklyLifeReviewSnapshot extends Equatable {
  final DateTime weekStart;
  final DateTime weekEnd;
  final int overallScore;
  final double habitConsistencyPct;
  final double priorWeekHabitPct;
  final String? strongestHabitTitle;
  final double totalSpentWeek;
  final double priorWeekSpent;
  final double totalIncomeWeek;
  final double weekdayAvgSpend;
  final double weekendAvgSpend;
  final List<MicroSpendLeakage> microLeakages;
  final int focusMinutesWeek;
  final int tasksCompletedWeek;
  final int tasksTotalWeek;
  final String peakFocusDayLabel;
  final String crossDomainHeadline;
  final String crossDomainDetail;
  final List<String> nextWeekSuggestions;

  const WeeklyLifeReviewSnapshot({
    required this.weekStart,
    required this.weekEnd,
    required this.overallScore,
    required this.habitConsistencyPct,
    required this.priorWeekHabitPct,
    this.strongestHabitTitle,
    required this.totalSpentWeek,
    required this.priorWeekSpent,
    required this.totalIncomeWeek,
    required this.weekdayAvgSpend,
    required this.weekendAvgSpend,
    required this.microLeakages,
    required this.focusMinutesWeek,
    required this.tasksCompletedWeek,
    required this.tasksTotalWeek,
    required this.peakFocusDayLabel,
    required this.crossDomainHeadline,
    required this.crossDomainDetail,
    required this.nextWeekSuggestions,
  });

  double get habitDeltaPct => habitConsistencyPct - priorWeekHabitPct;

  double get spendDelta => totalSpentWeek - priorWeekSpent;

  /// Generates a clean Markdown review ready to save directly into Notes.
  String toMarkdownNote() {
    final buf = StringBuffer()
      ..writeln(
        'Weekly Life Review (${AppDateUtils.formatDate(weekStart)} - ${AppDateUtils.formatDate(weekEnd)})',
      )
      ..writeln()
      ..writeln('- Life Score: $overallScore / 100')
      ..writeln(
        '- Habits: ${habitConsistencyPct.round()}% consistency${strongestHabitTitle != null ? ' (Strongest: $strongestHabitTitle)' : ''}',
      )
      ..writeln(
        '- Money: Spent ${CurrencyUtils.format(totalSpentWeek, decimals: 0)} | Earned ${CurrencyUtils.format(totalIncomeWeek, decimals: 0)}',
      )
      ..writeln(
        '- Focus & Tasks: ${focusMinutesWeek}m deep work, $tasksCompletedWeek/$tasksTotalWeek tasks done',
      );
    if (microLeakages.isNotEmpty) {
      final top = microLeakages.first;
      buf.writeln(
        '- Micro-Spend Radar: ${top.transactionCount} small ${top.categoryLabel} spends totaled ${CurrencyUtils.format(top.totalAmount, decimals: 0)}',
      );
    }
    buf
      ..writeln()
      ..writeln('Key Insight: $crossDomainHeadline')
      ..writeln(crossDomainDetail)
      ..writeln()
      ..writeln('Next Week Actions:');
    for (final s in nextWeekSuggestions) {
      buf.writeln('[ ] $s');
    }
    return buf.toString().trim();
  }

  @override
  List<Object?> get props => [
    weekStart,
    weekEnd,
    overallScore,
    habitConsistencyPct,
    priorWeekHabitPct,
    strongestHabitTitle,
    totalSpentWeek,
    priorWeekSpent,
    totalIncomeWeek,
    weekdayAvgSpend,
    weekendAvgSpend,
    microLeakages,
    focusMinutesWeek,
    tasksCompletedWeek,
    tasksTotalWeek,
    peakFocusDayLabel,
    crossDomainHeadline,
    crossDomainDetail,
    nextWeekSuggestions,
  ];
}

/// Pure-Dart cross-domain weekly intelligence engine combining Habits, Focus,
/// Tasks, Daily Energy, and Money into truthful local insights & micro-leakage
/// alerts (100% offline on-device).
class WeeklyLifeReviewEngine {
  const WeeklyLifeReviewEngine();

  static const double _microSpendThreshold = 400.0;
  static const List<String> _weekdayNames = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  WeeklyLifeReviewSnapshot compute({
    required List<HabitEntity> habits,
    required List<TransactionEntity> transactions,
    required List<PlannerItemEntity> plannerItems,
    List<PomodoroSession> pomodoroSessions = const [],
    List<DailyEnergyLog> energyLogs = const [],
    DateTime? now,
  }) {
    final refNow = now ?? DateTime.now();
    final today = DateTime(refNow.year, refNow.month, refNow.day);
    final weekStart = today.subtract(const Duration(days: 6));
    final priorStart = today.subtract(const Duration(days: 13));

    // 1. Habits consistency (this 7d vs prior 7d)
    var thisHabitHits = 0;
    var priorHabitHits = 0;
    final possiblePerWeek = habits.length * 7;

    final habitScoreByDay = <String, double>{};
    for (var d = 0; d < 7; d++) {
      final iso = AppDateUtils.formatApiDate(weekStart.add(Duration(days: d)));
      var dayHits = 0;
      for (final h in habits) {
        final done =
            (d == 6 && h.isDoneToday) || h.completedDates.contains(iso);
        if (done) {
          thisHabitHits++;
          dayHits++;
        }
      }
      habitScoreByDay[iso] = habits.isEmpty ? 0.0 : dayHits / habits.length;
    }

    for (var d = 0; d < 7; d++) {
      final iso = AppDateUtils.formatApiDate(priorStart.add(Duration(days: d)));
      for (final h in habits) {
        if (h.completedDates.contains(iso)) priorHabitHits++;
      }
    }

    final habitPct = possiblePerWeek == 0
        ? 0.0
        : (thisHabitHits / possiblePerWeek) * 100.0;
    final priorHabitPct = possiblePerWeek == 0
        ? 0.0
        : (priorHabitHits / possiblePerWeek) * 100.0;

    HabitEntity? strongest;
    for (final h in habits) {
      if (strongest == null || h.streakDays > strongest.streakDays) {
        strongest = h;
      }
    }

    // 2. Money velocity, weekday vs weekend burn, and Micro-Spend Leakage Radar
    double totalSpentWeek = 0;
    double priorWeekSpent = 0;
    double totalIncomeWeek = 0;
    double weekdaySpent = 0;
    double weekendSpent = 0;
    final spendByDay = <String, double>{};
    final microBuckets = <String, ({int count, double sum})>{};

    for (final tx in transactions) {
      final dt = tx.dateTime;
      final dayOnly = DateTime(dt.year, dt.month, dt.day);
      final isThisWeek =
          !dayOnly.isBefore(weekStart) && !dayOnly.isAfter(today);
      final isPriorWeek =
          !dayOnly.isBefore(priorStart) && dayOnly.isBefore(weekStart);

      if (isThisWeek) {
        if (tx.isIncome) {
          totalIncomeWeek += tx.amount;
        } else if (tx.isExpense) {
          totalSpentWeek += tx.amount;
          final iso = AppDateUtils.formatApiDate(dayOnly);
          spendByDay[iso] = (spendByDay[iso] ?? 0) + tx.amount;

          if (dayOnly.weekday >= DateTime.saturday) {
            weekendSpent += tx.amount;
          } else {
            weekdaySpent += tx.amount;
          }

          if (tx.amount <= _microSpendThreshold) {
            final key = tx.categoryInfo.key;
            final prev = microBuckets[key] ?? (count: 0, sum: 0.0);
            microBuckets[key] = (
              count: prev.count + 1,
              sum: prev.sum + tx.amount,
            );
          }
        }
      } else if (isPriorWeek && tx.isExpense) {
        priorWeekSpent += tx.amount;
      }
    }

    final microLeakages = <MicroSpendLeakage>[];
    for (final entry in microBuckets.entries) {
      if (entry.value.count >= 3) {
        final cat = MoneyCategory.resolve(entry.key);
        microLeakages.add(
          MicroSpendLeakage(
            categoryKey: entry.key,
            categoryLabel: cat.label,
            transactionCount: entry.value.count,
            totalAmount: entry.value.sum,
          ),
        );
      }
    }
    microLeakages.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

    final weekdayAvg = weekdaySpent / 5.0;
    final weekendAvg = weekendSpent / 2.0;

    // 3. Focus & Tasks
    var focusMinutesWeek = 0;
    final focusByWeekday = <int, int>{};
    for (final s in pomodoroSessions) {
      final dt = DateTime.tryParse(s.completedAt);
      if (dt == null) continue;
      final dayOnly = DateTime(dt.year, dt.month, dt.day);
      if (!dayOnly.isBefore(weekStart) && !dayOnly.isAfter(today)) {
        focusMinutesWeek += s.durationMinutes;
        focusByWeekday[dayOnly.weekday] =
            (focusByWeekday[dayOnly.weekday] ?? 0) + s.durationMinutes;
      }
    }

    String peakFocusDay = 'Today';
    var bestMins = -1;
    for (final entry in focusByWeekday.entries) {
      if (entry.value > bestMins) {
        bestMins = entry.value;
        peakFocusDay = _weekdayNames[(entry.key - 1).clamp(0, 6)];
      }
    }

    final weekStartIso = AppDateUtils.formatApiDate(weekStart);
    final todayIso = AppDateUtils.formatApiDate(today);
    final weekTasks = plannerItems.where((p) {
      if (p.date.isEmpty) return true;
      return p.date.compareTo(weekStartIso) >= 0 &&
          p.date.compareTo(todayIso) <= 0;
    }).toList();
    final tasksDone = weekTasks.where((p) => p.isDone).length;

    // 4. Truthful Cross-Domain Correlation Insight
    final highHabitSpends = <double>[];
    final lowHabitSpends = <double>[];
    for (final entry in habitScoreByDay.entries) {
      final daySpend = spendByDay[entry.key] ?? 0.0;
      if (entry.value >= 0.7) {
        highHabitSpends.add(daySpend);
      } else {
        lowHabitSpends.add(daySpend);
      }
    }

    String insightHeadline;
    String insightDetail;
    if (highHabitSpends.length >= 2 &&
        lowHabitSpends.length >= 2 &&
        totalSpentWeek > 0) {
      final avgHigh =
          highHabitSpends.reduce((a, b) => a + b) / highHabitSpends.length;
      final avgLow =
          lowHabitSpends.reduce((a, b) => a + b) / lowHabitSpends.length;
      if (avgLow > avgHigh * 1.15 && avgLow > 0) {
        final pctLess = (((avgLow - avgHigh) / avgLow) * 100).round();
        insightHeadline = 'Strong habit days saved you $pctLess% on spend';
        insightDetail =
            'On days with 70%+ habits completed, you spent ${CurrencyUtils.format(avgHigh, decimals: 0)}/day vs ${CurrencyUtils.format(avgLow, decimals: 0)}/day on missed-habit days.';
      } else {
        insightHeadline = 'Steady rhythm across habits and spending';
        insightDetail =
            'Your daily spending stayed balanced even across busy days (${CurrencyUtils.format(totalSpentWeek / 7, decimals: 0)}/day average).';
      }
    } else if (weekendAvg > weekdayAvg * 1.35 && weekendSpent > 0) {
      final ratio = weekdayAvg > 0
          ? (weekendAvg / weekdayAvg).toStringAsFixed(1)
          : '2.0';
      insightHeadline = 'Weekend burn is ${ratio}x your weekday pace';
      insightDetail =
          'Weekends averaged ${CurrencyUtils.format(weekendAvg, decimals: 0)}/day vs ${CurrencyUtils.format(weekdayAvg, decimals: 0)}/day on weekdays.';
    } else if (energyLogs.length >= 3) {
      final highEnergyCount = energyLogs
          .where((e) => e.energyLevel == 3)
          .length;
      insightHeadline = '$highEnergyCount high-focus check-ins logged recently';
      insightDetail =
          'Front-load your toughest Work & Finance tasks on High-Focus mornings using Planner Auto-Plan.';
    } else {
      insightHeadline = 'Building your personal cross-domain baseline';
      insightDetail =
          'Keep logging habits, expenses, and morning energy check-ins to unlock deeper personal correlations.';
    }

    // 5. Actionable Next-Week Suggestions
    final suggestions = <String>[];
    if (microLeakages.isNotEmpty) {
      final top = microLeakages.first;
      suggestions.add(
        'Cap small ${top.categoryLabel} spends (${top.transactionCount} trips = ${CurrencyUtils.format(top.totalAmount, decimals: 0)} this week)',
      );
    }
    if (habitPct < 75 && habits.isNotEmpty) {
      suggestions.add('Use Morning Routine Stack to lift habit score past 80%');
    }
    if (weekTasks.length - tasksDone > 0) {
      suggestions.add(
        'Run Planner Auto-Plan to clear ${weekTasks.length - tasksDone} open tasks',
      );
    }
    if (suggestions.isEmpty) {
      suggestions.add('Sweep weekly surplus into your top Savings Pocket');
    }

    // 6. Composite Weekly Score (0..100)
    final taskRatio = weekTasks.isEmpty ? 0.85 : tasksDone / weekTasks.length;
    final focusFactor = (focusMinutesWeek / 180.0).clamp(0.25, 1.0);
    final spendFactor = totalIncomeWeek > 0
        ? (1.0 - (totalSpentWeek / (totalIncomeWeek * 1.2))).clamp(0.2, 1.0)
        : 0.78;
    final score =
        ((habitPct / 100.0) * 35 +
                taskRatio * 25 +
                spendFactor * 25 +
                focusFactor * 15)
            .round()
            .clamp(0, 100);

    return WeeklyLifeReviewSnapshot(
      weekStart: weekStart,
      weekEnd: today,
      overallScore: score,
      habitConsistencyPct: habitPct,
      priorWeekHabitPct: priorHabitPct,
      strongestHabitTitle: strongest?.title,
      totalSpentWeek: totalSpentWeek,
      priorWeekSpent: priorWeekSpent,
      totalIncomeWeek: totalIncomeWeek,
      weekdayAvgSpend: weekdayAvg,
      weekendAvgSpend: weekendAvg,
      microLeakages: microLeakages,
      focusMinutesWeek: focusMinutesWeek,
      tasksCompletedWeek: tasksDone,
      tasksTotalWeek: weekTasks.length,
      peakFocusDayLabel: peakFocusDay,
      crossDomainHeadline: insightHeadline,
      crossDomainDetail: insightDetail,
      nextWeekSuggestions: suggestions,
    );
  }
}
