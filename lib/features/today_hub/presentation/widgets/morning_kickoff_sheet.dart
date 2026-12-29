import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../../../planner/domain/entities/planner_item_entity.dart';
import '../../../planner/domain/services/smart_day_scheduler.dart';
import '../../../planner/domain/usecases/get_planner_items_usecase.dart';
import '../../../planner/domain/usecases/manage_planner_items_usecase.dart';
import '../../data/datasources/daily_energy_service.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../../domain/usecases/manage_habits_usecase.dart';

/// 60-Second Guided Morning Kickoff Ritual (counterpart to EveningWrapUpSheet).
///
/// 1. Check in with today's energy level & optional intention
/// 2. Pick up to 3 Most Important Tasks (MITs) from pending/overdue items
/// 3. Auto-slot those MITs into Today's Timeline in 1 tap
class MorningKickoffSheet extends StatefulWidget {
  final double safeDailyLimit;
  final VoidCallback? onCompleted;

  const MorningKickoffSheet({
    super.key,
    required this.safeDailyLimit,
    this.onCompleted,
  });

  static Future<bool?> show(
    BuildContext context, {
    required double safeDailyLimit,
    VoidCallback? onCompleted,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => MorningKickoffSheet(
        safeDailyLimit: safeDailyLimit,
        onCompleted: onCompleted,
      ),
    );
  }

  @override
  State<MorningKickoffSheet> createState() => _MorningKickoffSheetState();
}

class _MorningKickoffSheetState extends State<MorningKickoffSheet> {
  static const SmartDayScheduler _scheduler = SmartDayScheduler();

  DailyEnergyLevel _energy = DailyEnergyLevel.steady;
  final TextEditingController _intentionCtrl = TextEditingController();
  List<PlannerItemEntity> _pendingTasks = const [];
  final Set<int> _selectedMitIds = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadData());
  }

  @override
  void dispose() {
    _intentionCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      if (sl.isRegistered<DailyEnergyService>()) {
        final log = await sl<DailyEnergyService>().getTodayLog();
        if (log != null && mounted) {
          _energy = DailyEnergyLevelX.fromInt(log.energyLevel);
          _intentionCtrl.text = log.focusIntention;
        }
      }
      if (sl.isRegistered<GetPlannerItemsUseCase>()) {
        final all = await sl<GetPlannerItemsUseCase>()('all');
        final pending = all.where((p) => !p.isDone).take(6).toList();
        if (mounted) {
          setState(() {
            _pendingTasks = pending;
            for (final p in pending.take(3)) {
              _selectedMitIds.add(p.id);
            }
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _finishKickoff() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    unawaited(HapticFeedback.mediumImpact());

    try {
      if (sl.isRegistered<DailyEnergyService>()) {
        await sl<DailyEnergyService>().saveTodayEnergy(
          energyLevel: _energy.value,
          focusIntention: _intentionCtrl.text,
        );
      }

      final chosen = _pendingTasks
          .where((p) => _selectedMitIds.contains(p.id))
          .toList();
      if (chosen.isNotEmpty) {
        final proposal = _scheduler.buildProposal(
          allTasks: chosen,
          energyLevel: _energy,
        );
        final todayIso = AppDateUtils.formatApiDate(DateTime.now());
        final updatePlanner = sl.isRegistered<UpdatePlannerItemUseCase>()
            ? sl<UpdatePlannerItemUseCase>()
            : null;
        final addTimeline = sl.isRegistered<AddTimelineItemUseCase>()
            ? sl<AddTimelineItemUseCase>()
            : null;

        for (final slot in proposal.scheduledSlots) {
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

      if (sl.isRegistered<WorkspaceSyncBus>()) {
        sl<WorkspaceSyncBus>().notify(const {
          WorkspaceDomain.planner,
          WorkspaceDomain.timeline,
        }, origin: 'morning_kickoff');
      }

      widget.onCompleted?.call();
      if (!mounted) return;
      Navigator.of(context).pop(true);
      SnackbarUtils.showSuccess(
        context,
        chosen.isEmpty
            ? 'Morning check-in saved (${_energy.label})'
            : 'Day planned: ${chosen.length} priorities slotted onto Today',
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        decoration: BoxDecoration(
          color: palette.scaffold,
          borderRadius: AppRadius.topXxl,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.divider,
                    borderRadius: AppRadius.radiusFull,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AppPremiumHeroCard.indigo(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.textWhite.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.wb_sunny_outlined,
                        color: AppColors.goldMetallic,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            'Morning Kickoff',
                            style: text.titleMedium?.copyWith(
                              color: AppColors.textWhite,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          AppText.labelSmall(
                            'Safe to spend today: ${CurrencyUtils.format(widget.safeDailyLimit, decimals: 0)}',
                            color: AppColors.textWhite.withValues(alpha: 0.78),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              AppText.titleSmall(
                'How is your energy today?',
                color: palette.heading,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final level in DailyEnergyLevel.values) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _energy = level);
                        },
                        child: Container(
                          margin: EdgeInsets.only(
                            right: level == DailyEnergyLevel.high ? 0 : 8,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: _energy == level
                                ? AppColors.primary.withValues(alpha: 0.14)
                                : palette.card,
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(
                              color: _energy == level
                                  ? AppColors.primary
                                  : palette.divider,
                              width: _energy == level ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                level == DailyEnergyLevel.high
                                    ? Icons.bolt_rounded
                                    : level == DailyEnergyLevel.steady
                                    ? Icons.balance_rounded
                                    : Icons.spa_outlined,
                                size: 20,
                                color: _energy == level
                                    ? AppColors.primary
                                    : palette.caption,
                              ),
                              const SizedBox(height: 4),
                              AppText.labelSmall(
                                level.label,
                                color: _energy == level
                                    ? AppColors.primary
                                    : palette.heading,
                                fontWeight: FontWeight.w700,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _intentionCtrl,
                decoration: InputDecoration(
                  hintText: 'One-line intention for today (optional)...',
                  filled: true,
                  fillColor: palette.card,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.radiusMd,
                    borderSide: BorderSide(color: palette.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.radiusMd,
                    borderSide: BorderSide(color: palette.divider),
                  ),
                ),
              ),

              if (_pendingTasks.isNotEmpty) ...[
                const SizedBox(height: 16),
                AppText.titleSmall(
                  'Pick up to 3 top priorities to auto-block',
                  color: palette.heading,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 8),
                for (final task in _pendingTasks) ...[
                  InkWell(
                    borderRadius: AppRadius.radiusMd,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() {
                        if (_selectedMitIds.contains(task.id)) {
                          _selectedMitIds.remove(task.id);
                        } else if (_selectedMitIds.length < 3) {
                          _selectedMitIds.add(task.id);
                        }
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 7),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: AppRadius.radiusMd,
                        border: Border.all(
                          color: _selectedMitIds.contains(task.id)
                              ? AppColors.primary.withValues(alpha: 0.45)
                              : palette.divider,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _selectedMitIds.contains(task.id)
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 19,
                            color: _selectedMitIds.contains(task.id)
                                ? AppColors.primary
                                : palette.caption,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AppText.bodyMedium(
                              task.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              color: palette.heading,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (task.isOverdue)
                            const AppText.labelSmall(
                              'Overdue',
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  key: const ValueKey('confirm_morning_kickoff_btn'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.radiusMd,
                    ),
                  ),
                  onPressed: _isSaving ? null : _finishKickoff,
                  icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
                  label: AppText.titleSmall(
                    _selectedMitIds.isEmpty
                        ? 'Save Morning Check-In'
                        : 'Plan My Day (${_selectedMitIds.length} ${_selectedMitIds.length == 1 ? 'Priority' : 'Priorities'})',
                    color: AppColors.textWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
