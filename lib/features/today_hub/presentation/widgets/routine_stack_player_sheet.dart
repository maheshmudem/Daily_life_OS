import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/services/tts/tts_service.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_text.dart';
import '../../domain/entities/habit_entity.dart';
import '../bloc/today_hub_bloc.dart';

/// Guided step-by-step routine stack player with optional pace timer, TTS voice
/// cue, and Resilient Streak Shield protection.
class RoutineStackPlayerSheet extends StatefulWidget {
  final List<HabitEntity> habits;
  final TodayHubBloc bloc;
  final int shieldsAvailable;

  const RoutineStackPlayerSheet({
    super.key,
    required this.habits,
    required this.bloc,
    this.shieldsAvailable = 1,
  });

  static Future<void> show(
    BuildContext context, {
    required List<HabitEntity> habits,
    required TodayHubBloc bloc,
    int shieldsAvailable = 1,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => RoutineStackPlayerSheet(
        habits: habits,
        bloc: bloc,
        shieldsAvailable: shieldsAvailable,
      ),
    );
  }

  @override
  State<RoutineStackPlayerSheet> createState() =>
      _RoutineStackPlayerSheetState();
}

class _RoutineStackPlayerSheetState extends State<RoutineStackPlayerSheet> {
  late final AppTtsService _tts = getAppTtsService();
  String _scope = 'pending';
  int _currentIndex = 0;
  int _elapsedSeconds = 0;
  bool _timerRunning = false;
  Timer? _paceTimer;
  final Set<int> _completedIdsInSession = <int>{};
  final Set<int> _shieldedIdsInSession = <int>{};

  List<HabitEntity> get _playlist {
    if (_scope == 'all') return widget.habits;
    return widget.habits
        .where(
          (h) =>
              !h.isDoneToday &&
              !h.isSkippedToday &&
              !_completedIdsInSession.contains(h.id) &&
              !_shieldedIdsInSession.contains(h.id),
        )
        .toList();
  }

  @override
  void dispose() {
    _paceTimer?.cancel();
    unawaited(_tts.stop());
    super.dispose();
  }

  void _toggleTimer() {
    if (_timerRunning) {
      _paceTimer?.cancel();
      setState(() => _timerRunning = false);
      return;
    }
    setState(() => _timerRunning = true);
    _paceTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds++);
    });
  }

  void _resetStepTimer() {
    _paceTimer?.cancel();
    _timerRunning = false;
    _elapsedSeconds = 0;
  }

  String _formatElapsed(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _speakStep(HabitEntity habit) async {
    final desc = habit.description.trim().isNotEmpty
        ? habit.description.trim()
        : 'Focus on ${habit.title} to build your ${habit.category.toLowerCase()} streak.';
    await _tts.speak('Next routine step: ${habit.title}. $desc');
  }

  void _completeCurrent(HabitEntity habit) {
    unawaited(HapticFeedback.mediumImpact());
    if (!habit.isDoneToday) {
      widget.bloc.add(ToggleHabit(habit.id));
    }
    setState(() {
      _completedIdsInSession.add(habit.id);
      _resetStepTimer();
      final nextList = _playlist;
      if (_currentIndex >= nextList.length) {
        _currentIndex = 0;
      }
    });
  }

  void _shieldSkipCurrent(HabitEntity habit) {
    unawaited(HapticFeedback.lightImpact());
    widget.bloc.add(SkipHabit(habit.id));
    setState(() {
      _shieldedIdsInSession.add(habit.id);
      _resetStepTimer();
      final nextList = _playlist;
      if (_currentIndex >= nextList.length) {
        _currentIndex = 0;
      }
    });
    SnackbarUtils.showInfo(
      context,
      'Streak shield protected "${habit.title}" for today',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final media = MediaQuery.of(context);
    final items = _playlist;
    final safeIndex = items.isEmpty
        ? 0
        : _currentIndex.clamp(0, items.length - 1);
    final activeHabit = items.isEmpty ? null : items[safeIndex];

    return Container(
      key: const ValueKey('routine_stack_player_sheet'),
      constraints: BoxConstraints(maxHeight: media.size.height * 0.86),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.xs,
        AppSpacing.pageGutter,
        AppSpacing.lg + media.viewInsets.bottom + media.padding.bottom,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.topXl,
        border: Border.all(color: palette.border),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: AppSheetHandle()),
            AppSpacing.gapH12,
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(
                      alpha: palette.isDark ? 0.22 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.play_lesson_rounded,
                    size: 19,
                    color: AppColors.primary,
                  ),
                ),
                AppSpacing.gapW12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.titleMedium(
                        'Guided Routine Flow',
                        color: palette.heading,
                      ),
                      const SizedBox(height: 2),
                      AppText.caption(
                        widget.shieldsAvailable > 0
                            ? '${widget.shieldsAvailable} streak shield${widget.shieldsAvailable == 1 ? "" : "s"} available today'
                            : 'Complete one step at a time',
                        color: palette.caption,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 21,
                    color: palette.caption,
                  ),
                ),
              ],
            ),
            AppSpacing.gapH12,
            AppSegmentedControl<String>(
              selected: _scope,
              onChanged: (next) => setState(() {
                _scope = next;
                _currentIndex = 0;
                _resetStepTimer();
              }),
              options: [
                AppSegmentOption(
                  value: 'pending',
                  label: 'Remaining',
                  icon: Icons.radio_button_unchecked_rounded,
                  badge:
                      '${widget.habits.where((h) => !h.isDoneToday && !h.isSkippedToday && !_completedIdsInSession.contains(h.id) && !_shieldedIdsInSession.contains(h.id)).length}',
                ),
                AppSegmentOption(
                  value: 'all',
                  label: 'All habits',
                  icon: Icons.layers_outlined,
                  badge: '${widget.habits.length}',
                ),
              ],
            ),
            AppSpacing.gapH16,
            if (activeHabit == null)
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: AppRadius.radiusLg,
                  border: Border.all(color: palette.divider),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.success.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: AppColors.success,
                        size: 28,
                      ),
                    ),
                    AppSpacing.gapH12,
                    AppText.titleMedium(
                      'Routine stack complete',
                      textAlign: TextAlign.center,
                      color: palette.heading,
                    ),
                    const SizedBox(height: 4),
                    AppText.bodySmall(
                      _completedIdsInSession.isNotEmpty
                          ? 'You finished ${_completedIdsInSession.length} step${_completedIdsInSession.length == 1 ? "" : "s"} in this session.'
                          : 'Every scheduled habit for today is accounted for.',
                      textAlign: TextAlign.center,
                      color: palette.caption,
                    ),
                    AppSpacing.gapH16,
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textWhite,
                      ),
                      child: const AppText('Back to Today'),
                    ),
                  ],
                ),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted.withValues(
                    alpha: palette.isDark ? 0.55 : 0.78,
                  ),
                  borderRadius: AppRadius.radiusLg,
                  border: Border.all(color: palette.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: palette.card,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: palette.divider),
                          ),
                          child: AppText.captionBold(
                            'Step ${safeIndex + 1} of ${items.length}',
                            color: palette.heading,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.moduleTime.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.local_fire_department_rounded,
                                size: 13,
                                color: AppColors.moduleTime,
                              ),
                              const SizedBox(width: 4),
                              AppText.captionBold(
                                '${activeHabit.streakDays}d streak',
                                color: AppColors.moduleTime,
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Speak routine cue',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _speakStep(activeHabit),
                          icon: const Icon(
                            Icons.volume_up_rounded,
                            size: 19,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapH12,
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: activeHabit.color.withValues(
                              alpha: palette.isDark ? 0.24 : 0.14,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            activeHabit.icon,
                            color: activeHabit.color,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText(
                                activeHabit.title,
                                style: text.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: palette.heading,
                                ),
                              ),
                              const SizedBox(height: 2),
                              AppText.caption(
                                activeHabit.description.trim().isNotEmpty
                                    ? activeHabit.description
                                    : '${activeHabit.category} routine',
                                color: palette.caption,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    AppSpacing.gapH16,
                    // Optional Step Pace Timer Strip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: AppRadius.radiusMd,
                        border: Border.all(color: palette.divider),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _timerRunning
                                ? Icons.timer_rounded
                                : Icons.timer_outlined,
                            size: 17,
                            color: _timerRunning
                                ? AppColors.primary
                                : palette.caption,
                          ),
                          const SizedBox(width: 8),
                          AppText(
                            _formatElapsed(_elapsedSeconds),
                            style: text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: palette.heading,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppText.caption(
                              _timerRunning ? 'Focusing now' : 'Pace timer',
                              color: palette.caption,
                            ),
                          ),
                          TextButton(
                            key: const ValueKey('routine_toggle_timer_btn'),
                            onPressed: _toggleTimer,
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              minimumSize: const Size(0, 30),
                            ),
                            child: AppText.captionBold(
                              _timerRunning ? 'Pause' : 'Start timer',
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.gapH16,
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('routine_shield_skip_btn'),
                      onPressed: () => _shieldSkipCurrent(activeHabit),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        side: BorderSide(color: palette.border),
                        foregroundColor: palette.heading,
                      ),
                      icon: const Icon(
                        Icons.shield_outlined,
                        size: 17,
                        color: AppColors.moduleMoney,
                      ),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AppText('Use Shield'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      key: const ValueKey('routine_complete_next_btn'),
                      onPressed: () => _completeCurrent(activeHabit),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.textWhite,
                      ),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AppText(
                          items.length > 1
                              ? 'Complete & Next'
                              : 'Finish Routine',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (items.length > 1) ...[
                AppSpacing.gapH8,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: safeIndex > 0
                          ? () => setState(() {
                              _currentIndex = safeIndex - 1;
                              _resetStepTimer();
                            })
                          : null,
                      child: const AppText('Previous'),
                    ),
                    TextButton(
                      onPressed: safeIndex < items.length - 1
                          ? () => setState(() {
                              _currentIndex = safeIndex + 1;
                              _resetStepTimer();
                            })
                          : null,
                      child: const AppText('Next step'),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
