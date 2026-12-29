import 'package:flutter/material.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/widgets/horizontal_fade_strip.dart';

/// Compact, auto-expanding inline quick-add card for the Reminders tab.
///
/// When [initiallyExpanded] is `false` (default on PlannerPage mobile), it stays
/// as a sleek ~82dp card so real tasks remain immediately visible above the fold.
/// Focusing or typing smoothly expands the time, category, and priority chips
/// plus any optional [expandedFooter] (e.g. quick templates).
class SetReminderCard extends StatefulWidget {
  static const double _controlHeight = 32;

  final TextEditingController controller;
  final TimeOfDay selectedTime;
  final String selectedCategory;
  final Color categoryColor;
  final IconData categoryIcon;
  final String selectedPriority;
  final String? targetDateLabel;
  final bool isDark;
  final bool initiallyExpanded;
  final Widget? expandedFooter;
  final VoidCallback onPickTime;
  final VoidCallback onCycleCategory;
  final VoidCallback? onCyclePriority;
  final VoidCallback? onClearTargetDate;
  final VoidCallback onSubmit;
  final VoidCallback onOpenFullOptions;

  const SetReminderCard({
    super.key,
    required this.controller,
    required this.selectedTime,
    required this.selectedCategory,
    required this.categoryColor,
    required this.categoryIcon,
    this.selectedPriority = 'medium',
    this.targetDateLabel,
    required this.isDark,
    this.initiallyExpanded = true,
    this.expandedFooter,
    required this.onPickTime,
    required this.onCycleCategory,
    this.onCyclePriority,
    this.onClearTargetDate,
    required this.onSubmit,
    required this.onOpenFullOptions,
  });

  @override
  State<SetReminderCard> createState() => _SetReminderCardState();
}

class _SetReminderCardState extends State<SetReminderCard> {
  final FocusNode _focusNode = FocusNode();
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded || widget.controller.text.isNotEmpty;
    _focusNode.addListener(_handleFocusChange);
    widget.controller.addListener(_handleTextChange);
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus && !_isExpanded && mounted) {
      setState(() => _isExpanded = true);
    }
  }

  void _handleTextChange() {
    if (widget.controller.text.isNotEmpty && !_isExpanded && mounted) {
      setState(() => _isExpanded = true);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    widget.controller.removeListener(_handleTextChange);
    super.dispose();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  ({String label, Color color}) _priorityVisual(String p) {
    switch (p) {
      case 'urgent':
        return (label: 'Urgent', color: AppColors.error);
      case 'high':
        return (label: 'High', color: AppColors.focusPomodoro);
      case 'low':
        return (label: 'Low', color: AppColors.success);
      case 'medium':
      default:
        return (label: 'Med', color: AppColors.primary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = context.text;
    final headingColor = palette.heading;
    final captionColor = palette.caption;
    final borderColor = palette.divider;
    final fieldFill = palette.surfaceMuted;
    final prio = _priorityVisual(widget.selectedPriority);

    final submitBtn = FilledButton(
      onPressed: widget.onSubmit,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.moduleTime.withValues(
          alpha: palette.isDark ? 0.24 : 0.14,
        ),
        foregroundColor: palette.isDark
            ? AppColors.moduleTimeLight
            : AppColors.moduleTimeDark,
        elevation: 0,
        minimumSize: const Size(0, SetReminderCard._controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        textStyle: context.text.captionBold.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: const AppText(StringConstants.setReminder),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Compact Header: Quick reminder · Date Badge · Full options ───
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: AppText(
                        'Quick reminder',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: headingColor,
                        ),
                      ),
                    ),
                    if (widget.targetDateLabel != null) ...[
                      const SizedBox(width: 8),
                      Flexible(
                        child: InkWell(
                          borderRadius: AppRadius.radiusFull,
                          onTap: widget.onClearTargetDate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.moduleTime.withValues(
                                alpha: palette.isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: AppRadius.radiusFull,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.event_rounded,
                                  size: 11,
                                  color: AppColors.moduleTime,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: AppText.captionBold(
                                    widget.targetDateLabel!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.moduleTime,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              InkWell(
                borderRadius: AppRadius.radiusXs,
                onTap: widget.onOpenFullOptions,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(6, 2, 2, 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppText.captionBold(
                        'Full options',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.moduleTime,
                      ),
                      const SizedBox(width: 1),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 16,
                        color: AppColors.moduleTime.withValues(alpha: 0.9),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // ── Input Row (inline Set Reminder button when collapsed) ────────
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 38,
                  decoration: BoxDecoration(
                    color: fieldFill,
                    borderRadius: AppRadius.radiusSm,
                  ),
                  alignment: Alignment.center,
                  child: TextField(
                    focusNode: _focusNode,
                    controller: widget.controller,
                    textInputAction: TextInputAction.done,
                    onTap: () {
                      if (!_isExpanded) setState(() => _isExpanded = true);
                    },
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: headingColor,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      hintText: StringConstants.reminderHint,
                      hintStyle: textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: captionColor,
                      ),
                      prefixIcon: const Icon(
                        Icons.alarm_add_rounded,
                        size: 16,
                        color: AppColors.moduleTime,
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 36,
                      ),
                      contentPadding: const EdgeInsets.fromLTRB(0, 8, 10, 8),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                    onSubmitted: (_) => widget.onSubmit(),
                  ),
                ),
              ),
              if (!_isExpanded) ...[const SizedBox(width: 8), submitBtn],
            ],
          ),

          // ── Expandable Options (Time · Category · Priority · Templates) ──
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_isExpanded
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final optionChips = <Widget>[
                              _OptionChip(
                                icon: Icons.schedule_rounded,
                                label: _formatTimeOfDay(widget.selectedTime),
                                color: AppColors.moduleTime,
                                isDark: palette.isDark,
                                onTap: widget.onPickTime,
                              ),
                              _OptionChip(
                                icon: widget.categoryIcon,
                                label: widget.selectedCategory,
                                color: widget.categoryColor,
                                isDark: palette.isDark,
                                onTap: widget.onCycleCategory,
                              ),
                              if (widget.onCyclePriority != null)
                                _OptionChip(
                                  icon: Icons.flag_rounded,
                                  label: prio.label,
                                  color: prio.color,
                                  isDark: palette.isDark,
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    widget.onCyclePriority!();
                                  },
                                ),
                            ];

                            if (constraints.maxWidth < 430) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Wrap(
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: optionChips,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      if (!widget.initiallyExpanded)
                                        TextButton(
                                          onPressed: () {
                                            _focusNode.unfocus();
                                            setState(() => _isExpanded = false);
                                          },
                                          style: TextButton.styleFrom(
                                            foregroundColor: palette.caption,
                                            minimumSize: const Size(0, 28),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                            ),
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          child: const AppText('Collapse'),
                                        )
                                      else
                                        const SizedBox.shrink(),
                                      submitBtn,
                                    ],
                                  ),
                                ],
                              );
                            }

                            return Row(
                              children: [
                                Expanded(
                                  child: HorizontalFadeStrip(
                                    fadeStart: 0.88,
                                    fadeColor: palette.card,
                                    child: SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      padding: const EdgeInsets.only(right: 14),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          for (
                                            var i = 0;
                                            i < optionChips.length;
                                            i++
                                          ) ...[
                                            if (i > 0) const SizedBox(width: 6),
                                            optionChips[i],
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                submitBtn,
                              ],
                            );
                          },
                        ),
                        if (widget.expandedFooter != null) ...[
                          const SizedBox(height: 8),
                          widget.expandedFooter!,
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final VoidCallback onTap;

  const _OptionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: isDark ? 0.2 : 0.11),
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        borderRadius: BorderRadius.circular(9),
        onTap: onTap,
        child: Container(
          height: SetReminderCard._controlHeight,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 5),
              AppText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
