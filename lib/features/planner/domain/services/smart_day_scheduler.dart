import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../today_hub/domain/entities/timeline_item_entity.dart';
import '../entities/planner_item_entity.dart';

enum DailyEnergyLevel { low, steady, high }

extension DailyEnergyLevelX on DailyEnergyLevel {
  int get value => switch (this) {
    DailyEnergyLevel.low => 1,
    DailyEnergyLevel.steady => 2,
    DailyEnergyLevel.high => 3,
  };

  String get label => switch (this) {
    DailyEnergyLevel.low => 'Low Energy',
    DailyEnergyLevel.steady => 'Steady',
    DailyEnergyLevel.high => 'High Focus',
  };

  String get guidance => switch (this) {
    DailyEnergyLevel.low => 'Caps today at 3 essentials with gentle buffers.',
    DailyEnergyLevel.steady => 'Balanced rhythm with 15-min breathers.',
    DailyEnergyLevel.high => 'Front-loads deep work into peak morning hours.',
  };

  static DailyEnergyLevel fromInt(int? raw) => switch (raw) {
    1 => DailyEnergyLevel.low,
    3 => DailyEnergyLevel.high,
    _ => DailyEnergyLevel.steady,
  };
}

@immutable
class ProposedTaskSlot extends Equatable {
  final PlannerItemEntity task;
  final String startTime24; // '09:00'
  final String endTime24; // '09:45'
  final String displayTime; // '09:00 AM'
  final int durationMinutes;
  final String reason;

  const ProposedTaskSlot({
    required this.task,
    required this.startTime24,
    required this.endTime24,
    required this.displayTime,
    required this.durationMinutes,
    required this.reason,
  });

  @override
  List<Object?> get props => [
    task,
    startTime24,
    endTime24,
    displayTime,
    durationMinutes,
    reason,
  ];
}

@immutable
class DayScheduleProposal extends Equatable {
  final DailyEnergyLevel energyLevel;
  final List<ProposedTaskSlot> scheduledSlots;
  final List<PlannerItemEntity> deferredTasks;
  final int freeMinutesRemaining;

  const DayScheduleProposal({
    required this.energyLevel,
    required this.scheduledSlots,
    required this.deferredTasks,
    required this.freeMinutesRemaining,
  });

  @override
  List<Object?> get props => [
    energyLevel,
    scheduledSlots,
    deferredTasks,
    freeMinutesRemaining,
  ];
}

/// Pure-Dart, energy-aware smart day auto-scheduler (`<2ms` deterministic).
///
/// Inspects existing occupied timeline blocks and slots unscheduled or overdue
/// [PlannerItemEntity] items into open windows based on priority, category
/// energy match, and the user's [DailyEnergyLevel].
class SmartDayScheduler {
  const SmartDayScheduler();

  static final RegExp _time24Regex = RegExp(r'^(\d{1,2}):(\d{2})$');
  static final RegExp _time12Regex = RegExp(
    r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
    caseSensitive: false,
  );

  DayScheduleProposal buildProposal({
    required List<PlannerItemEntity> allTasks,
    List<TimelineItemEntity> existingTimeline = const [],
    DailyEnergyLevel energyLevel = DailyEnergyLevel.steady,
    DateTime? now,
    int workdayStartHour = 8,
    int workdayEndHour = 21,
  }) {
    final refNow = now ?? DateTime.now();
    final startMin = (workdayStartHour * 60).clamp(360, 720);
    final endMin = (workdayEndHour * 60).clamp(startMin + 120, 23 * 60);

    // Determine earliest schedulable minute today (rounded up to 15-min grid)
    final nowMin = refNow.hour * 60 + refNow.minute;
    final roundedNow = ((nowMin + 14) ~/ 15) * 15;
    final effectiveStart = roundedNow > startMin && roundedNow < endMin - 45
        ? roundedNow
        : startMin;

    // 1. Collect occupied intervals from existing timeline items
    final occupied = <({int start, int end})>[];
    for (final item in existingTimeline) {
      if (item.isDone) continue;
      final m = _parseMinutes(item.time);
      if (m != null) {
        occupied.add((start: m, end: m + 45));
      }
    }

    // 2. Select pending tasks eligible for scheduling (overdue + today + undated)
    final todayIso =
        '${refNow.year.toString().padLeft(4, '0')}-${refNow.month.toString().padLeft(2, '0')}-${refNow.day.toString().padLeft(2, '0')}';

    final candidates = allTasks.where((t) {
      if (t.isDone) return false;
      if (t.date.isEmpty) return true;
      return t.date.compareTo(todayIso) <= 0;
    }).toList();

    // Sort by urgency & importance
    candidates.sort((a, b) {
      final scoreDiff = _taskScore(b).compareTo(_taskScore(a));
      if (scoreDiff != 0) return scoreDiff;
      return a.id.compareTo(b.id);
    });

    final maxTasks = switch (energyLevel) {
      DailyEnergyLevel.low => 3,
      DailyEnergyLevel.steady => 5,
      DailyEnergyLevel.high => 7,
    };
    final bufferMins = switch (energyLevel) {
      DailyEnergyLevel.low => 20,
      DailyEnergyLevel.steady => 15,
      DailyEnergyLevel.high => 10,
    };

    final scheduled = <ProposedTaskSlot>[];
    final deferred = <PlannerItemEntity>[];

    for (final task in candidates) {
      if (scheduled.length >= maxTasks) {
        deferred.add(task);
        continue;
      }

      final duration = _estimateDurationMinutes(task);
      final preferredStart = _preferredWindowStart(
        task,
        energyLevel: energyLevel,
        dayStart: effectiveStart,
      );

      final slotStart = _findOpenSlot(
        preferredStart: preferredStart,
        dayStart: effectiveStart,
        dayEnd: endMin,
        duration: duration,
        buffer: bufferMins,
        occupied: occupied,
      );

      if (slotStart == null) {
        deferred.add(task);
        continue;
      }

      final slotEnd = slotStart + duration;
      occupied.add((start: slotStart, end: slotEnd + bufferMins));

      scheduled.add(
        ProposedTaskSlot(
          task: task,
          startTime24: _fmt24(slotStart),
          endTime24: _fmt24(slotEnd),
          displayTime: _fmt12(slotStart),
          durationMinutes: duration,
          reason: _reasonForSlot(task, slotStart, energyLevel),
        ),
      );
    }

    // Sort proposal chronologically for clean timeline presentation
    scheduled.sort((a, b) => a.startTime24.compareTo(b.startTime24));

    final busyMins = occupied.fold<int>(0, (s, o) => s + (o.end - o.start));
    final freeMins = (endMin - effectiveStart - busyMins).clamp(0, 1440);

    return DayScheduleProposal(
      energyLevel: energyLevel,
      scheduledSlots: scheduled,
      deferredTasks: deferred,
      freeMinutesRemaining: freeMins,
    );
  }

  int _taskScore(PlannerItemEntity t) {
    var score = switch (t.priority) {
      'urgent' => 100,
      'high' => 75,
      'medium' => 50,
      _ => 25,
    };
    if (t.isOverdue) score += 20;
    if (t.category.toLowerCase() == 'work' ||
        t.category.toLowerCase() == 'finance') {
      score += 5;
    }
    return score;
  }

  int _estimateDurationMinutes(PlannerItemEntity t) {
    if (t.checklist.length >= 4) return 60;
    if (t.priority == 'urgent' || t.priority == 'high') return 45;
    return 30;
  }

  int _preferredWindowStart(
    PlannerItemEntity task, {
    required DailyEnergyLevel energyLevel,
    required int dayStart,
  }) {
    final cat = task.category.toLowerCase();
    if (energyLevel == DailyEnergyLevel.high &&
        (cat == 'work' || cat == 'health' || cat == 'important')) {
      return dayStart; // Peak morning slot
    }
    if (cat == 'finance') {
      return dayStart < 13 * 60 ? 13 * 60 : dayStart; // Early afternoon admin
    }
    if (cat == 'personal') {
      return dayStart < 17 * 60
          ? 17 * 60
          : dayStart; // Late afternoon / evening
    }
    return dayStart;
  }

  int? _findOpenSlot({
    required int preferredStart,
    required int dayStart,
    required int dayEnd,
    required int duration,
    required int buffer,
    required List<({int start, int end})> occupied,
  }) {
    // First search from preferredStart -> dayEnd, then wrap to dayStart -> preferredStart
    for (final range in [
      (from: preferredStart, to: dayEnd - duration),
      (from: dayStart, to: preferredStart - 15),
    ]) {
      for (var candidate = range.from; candidate <= range.to; candidate += 15) {
        final candEnd = candidate + duration;
        var collides = false;
        for (final occ in occupied) {
          if (candidate < occ.end && candEnd > occ.start) {
            collides = true;
            break;
          }
        }
        if (!collides) return candidate;
      }
    }
    return null;
  }

  String _reasonForSlot(
    PlannerItemEntity task,
    int startMin,
    DailyEnergyLevel energy,
  ) {
    if (task.isOverdue) return 'Overdue rescue block';
    if (startMin < 12 * 60 && energy == DailyEnergyLevel.high) {
      return 'Peak morning focus window';
    }
    if (task.priority == 'urgent' || task.priority == 'high') {
      return 'High-priority block';
    }
    if (startMin >= 17 * 60) return 'Evening wind-down slot';
    return 'Open energy-matched slot';
  }

  static int? _parseMinutes(String raw) {
    final trimmed = raw.trim();
    final m24 = _time24Regex.firstMatch(trimmed);
    if (m24 != null) {
      final h = int.tryParse(m24.group(1)!);
      final min = int.tryParse(m24.group(2)!);
      if (h != null && min != null) return h * 60 + min;
    }
    final m12 = _time12Regex.firstMatch(trimmed);
    if (m12 != null) {
      var h = int.tryParse(m12.group(1)!) ?? 9;
      final min = int.tryParse(m12.group(2)!) ?? 0;
      final mer = m12.group(3)!.toUpperCase();
      if (mer == 'PM' && h < 12) h += 12;
      if (mer == 'AM' && h == 12) h = 0;
      return h * 60 + min;
    }
    return null;
  }

  static String _fmt24(int minutes) {
    final h = (minutes ~/ 60).clamp(0, 23);
    final m = (minutes % 60).clamp(0, 59);
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  static String _fmt12(int minutes) {
    final h24 = (minutes ~/ 60).clamp(0, 23);
    final m = (minutes % 60).clamp(0, 59);
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 == 0 ? 12 : (h24 > 12 ? h24 - 12 : h24);
    return '${h12.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')} $period';
  }
}
