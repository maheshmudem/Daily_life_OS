import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../../../today_hub/data/datasources/daily_energy_service.dart';
import '../../../today_hub/domain/entities/timeline_item_entity.dart';
import '../../../today_hub/domain/usecases/get_today_timeline_usecase.dart';
import '../../../today_hub/domain/usecases/manage_habits_usecase.dart';
import '../../domain/entities/planner_item_entity.dart';
import '../../domain/services/smart_day_scheduler.dart';
import '../../domain/usecases/manage_planner_items_usecase.dart';

/// Interactive Preview & Approval Sheet for V2.0 Smart Day Auto-Scheduling.
class AutoPlanPreviewSheet extends StatefulWidget {
  final List<PlannerItemEntity> allTasks;
  final VoidCallback? onApplied;

  const AutoPlanPreviewSheet({
    super.key,
    required this.allTasks,
    this.onApplied,
  });

  static Future<bool?> show(
    BuildContext context, {
    required List<PlannerItemEntity> allTasks,
    VoidCallback? onApplied,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.transparent,
      builder: (_) =>
          AutoPlanPreviewSheet(allTasks: allTasks, onApplied: onApplied),
    );
  }

  @override
  State<AutoPlanPreviewSheet> createState() => _AutoPlanPreviewSheetState();
}

class _AutoPlanPreviewSheetState extends State<AutoPlanPreviewSheet> {
  static const SmartDayScheduler _scheduler = SmartDayScheduler();

  DailyEnergyLevel _energy = DailyEnergyLevel.steady;
  List<TimelineItemEntity> _timeline = const [];
  final Set<int> _excludedTaskIds = {};
  bool _pushDeferredTomorrow = true;
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadContext());
  }

  Future<void> _loadContext() async {
    try {
      DailyEnergyLevel resolvedEnergy = _energy;
      if (sl.isRegistered<DailyEnergyService>()) {
        final log = await sl<DailyEnergyService>().getTodayLog();
        if (log != null) {
          resolvedEnergy = DailyEnergyLevelX.fromInt(log.energyLevel);
        }
      }
      List<TimelineItemEntity> timeline = const [];
      if (sl.isRegistered<GetTodayTimelineUseCase>()) {
        timeline = await sl<GetTodayTimelineUseCase>()();
      }
      if (mounted) {
        setState(() {
          _energy = resolvedEnergy;
          _timeline = timeline;
        });
      }
    } catch (_) {}
  }

  DayScheduleProposal get _proposal => _scheduler.buildProposal(
    allTasks: widget.allTasks,
    existingTimeline: _timeline,
    energyLevel: _energy,
  );

  Future<void> _applySchedule() async {
    if (_isApplying) return;
    setState(() => _isApplying = true);
    unawaited(HapticFeedback.mediumImpact());

    try {
      final proposal = _proposal;
      final now = DateTime.now();
      final todayIso = AppDateUtils.formatApiDate(now);
      final tomorrowIso = AppDateUtils.formatApiDate(
        now.add(const Duration(days: 1)),
      );

      final updatePlanner = sl.isRegistered<UpdatePlannerItemUseCase>()
          ? sl<UpdatePlannerItemUseCase>()
          : null;
      final addTimeline = sl.isRegistered<AddTimelineItemUseCase>()
          ? sl<AddTimelineItemUseCase>()
          : null;

      if (sl.isRegistered<DailyEnergyService>()) {
        await sl<DailyEnergyService>().saveTodayEnergy(
          energyLevel: _energy.value,
        );
      }

      var appliedCount = 0;
      for (final slot in proposal.scheduledSlots) {
        if (_excludedTaskIds.contains(slot.task.id)) continue;
        appliedCount++;
        if (updatePlanner != null) {
          final t = slot.task;
          await updatePlanner(
            id: t.id,
            title: t.title,
            date: todayIso,
            startTime: slot.startTime24,
            endTime: slot.endTime24,
            category: t.category,
            colorValue: t.colorValue,
            iconCodePoint: t.iconCodePoint,
            repeatType: t.repeatType,
            repeatDays: t.repeatDays,
            endDate: t.endDate,
            priority: t.priority,
            reminderOffsetMinutes: t.reminderOffsetMinutes,
            checklist: t.checklist,
            notes: t.notes,
          );
        }
        if (addTimeline != null) {
          final alreadyOnTimeline = _timeline.any(
            (t) =>
                t.title.toLowerCase() == slot.task.title.toLowerCase() &&
                !t.isDone,
          );
          if (!alreadyOnTimeline) {
            await addTimeline(
              TimelineItemEntity(
                id: 0,
                time: slot.displayTime,
                title: slot.task.title,
                category: slot.task.category,
                colorValue: slot.task.colorValue,
                iconCodePoint: slot.task.iconCodePoint,
                isDone: false,
                action: 'Focus',
                date: todayIso,
              ),
            );
          }
        }
      }

      if (_pushDeferredTomorrow && updatePlanner != null) {
        for (final deferred in proposal.deferredTasks) {
          await updatePlanner(
            id: deferred.id,
            title: deferred.title,
            date: tomorrowIso,
            startTime: deferred.startTime,
            endTime: deferred.endTime,
            category: deferred.category,
            colorValue: deferred.colorValue,
            iconCodePoint: deferred.iconCodePoint,
            repeatType: deferred.repeatType,
            repeatDays: deferred.repeatDays,
            endDate: deferred.endDate,
            priority: deferred.priority,
            reminderOffsetMinutes: deferred.reminderOffsetMinutes,
            checklist: deferred.checklist,
            notes: deferred.notes,
          );
        }
      }

      if (sl.isRegistered<WorkspaceSyncBus>()) {
        sl<WorkspaceSyncBus>().notify(const {
          WorkspaceDomain.planner,
          WorkspaceDomain.timeline,
        }, origin: 'smart_auto_plan');
      }

      widget.onApplied?.call();
      if (!mounted) return;
      Navigator.of(context).pop(true);
      SnackbarUtils.showSuccess(
        context,
        'Scheduled $appliedCount ${appliedCount == 1 ? 'block' : 'blocks'} for today',
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isApplying = false);
        SnackbarUtils.showError(
          context,
          'Could not apply the schedule right now. Please try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final proposal = _proposal;
    final activeCount = proposal.scheduledSlots
        .where((s) => !_excludedTaskIds.contains(s.task.id))
        .length;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.86,
      ),
      decoration: BoxDecoration(
        color: palette.scaffold,
        borderRadius: AppRadius.topXxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            decoration: BoxDecoration(
              color: palette.divider,
              borderRadius: AppRadius.radiusFull,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 16, 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.moduleTime.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.auto_fix_high_rounded,
                    size: 19,
                    color: AppColors.moduleTime,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        'Auto-Plan Today',
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: palette.heading,
                        ),
                      ),
                      AppText.labelSmall(
                        _energy.guidance,
                        color: palette.caption,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: Icon(Icons.close_rounded, color: palette.caption),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: AppSegmentedControl<DailyEnergyLevel>(
              selected: _energy,
              accentColor: AppColors.moduleTime,
              onChanged: (v) {
                HapticFeedback.selectionClick();
                setState(() {
                  _energy = v;
                  _excludedTaskIds.clear();
                });
              },
              options: const [
                AppSegmentOption(
                  value: DailyEnergyLevel.low,
                  label: 'Low Energy',
                ),
                AppSegmentOption(
                  value: DailyEnergyLevel.steady,
                  label: 'Steady',
                ),
                AppSegmentOption(
                  value: DailyEnergyLevel.high,
                  label: 'High Focus',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: proposal.scheduledSlots.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 38,
                          color: AppColors.success,
                        ),
                        const SizedBox(height: 10),
                        AppText.titleSmall(
                          'Nothing overdue or unscheduled',
                          color: palette.heading,
                          fontWeight: FontWeight.w700,
                        ),
                        const SizedBox(height: 4),
                        AppText.bodySmall(
                          'Add a few tasks in Planner and Auto-Plan will time-block your day automatically.',
                          textAlign: TextAlign.center,
                          color: palette.caption,
                        ),
                      ],
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    children: [
                      for (final slot in proposal.scheduledSlots) ...[
                        _SlotPreviewRow(
                          slot: slot,
                          included: !_excludedTaskIds.contains(slot.task.id),
                          onToggle: () {
                            HapticFeedback.selectionClick();
                            setState(() {
                              if (_excludedTaskIds.contains(slot.task.id)) {
                                _excludedTaskIds.remove(slot.task.id);
                              } else {
                                _excludedTaskIds.add(slot.task.id);
                              }
                            });
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (proposal.deferredTasks.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(color: palette.divider),
                          ),
                          child: SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            value: _pushDeferredTomorrow,
                            activeTrackColor: AppColors.moduleTime,
                            title: AppText.labelLarge(
                              'Move ${proposal.deferredTasks.length} lower-priority ${proposal.deferredTasks.length == 1 ? 'task' : 'tasks'} to tomorrow',
                              color: palette.heading,
                            ),
                            subtitle: AppText.labelSmall(
                              'Protects your focus capacity for today',
                              color: palette.caption,
                            ),
                            onChanged: (v) =>
                                setState(() => _pushDeferredTomorrow = v),
                          ),
                        ),
                      ],
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                key: const ValueKey('apply_auto_plan_btn'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.moduleTime,
                  foregroundColor: AppColors.textWhite,
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.radiusMd,
                  ),
                ),
                onPressed: (_isApplying || activeCount == 0)
                    ? null
                    : _applySchedule,
                icon: const Icon(Icons.bolt_rounded, size: 18),
                label: AppText.titleSmall(
                  activeCount == 0
                      ? 'Select tasks to schedule'
                      : 'Apply $activeCount Scheduled ${activeCount == 1 ? 'Block' : 'Blocks'}',
                  color: AppColors.textWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlotPreviewRow extends StatelessWidget {
  final ProposedTaskSlot slot;
  final bool included;
  final VoidCallback onToggle;

  const _SlotPreviewRow({
    required this.slot,
    required this.included,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return InkWell(
      borderRadius: AppRadius.radiusMd,
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: AppRadius.radiusMd,
          border: Border.all(
            color: included
                ? AppColors.moduleTime.withValues(alpha: 0.45)
                : palette.divider,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.moduleTime.withValues(
                  alpha: included ? 0.14 : 0.06,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  AppText.labelSmall(
                    slot.displayTime,
                    color: included
                        ? AppColors.moduleTimeDark
                        : palette.caption,
                    fontWeight: FontWeight.w800,
                  ),
                  AppText.labelSmall(
                    '${slot.durationMinutes}m',
                    fontSize: 10,
                    color: palette.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    slot.task.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: included ? palette.heading : palette.caption,
                      decoration: included ? null : TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 2),
                  AppText.labelSmall(
                    '${slot.task.category}, ${slot.reason}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    color: palette.caption,
                  ),
                ],
              ),
            ),
            Icon(
              included
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: included ? AppColors.moduleTime : palette.caption,
            ),
          ],
        ),
      ),
    );
  }
}
