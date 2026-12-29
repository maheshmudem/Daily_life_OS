import 'package:flutter/material.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_inset_group.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/planner_item_entity.dart';

class SetReminderSheet extends StatefulWidget {
  final String initialTitle;
  final DateTime? initialDate;
  final TimeOfDay initialTime;
  final String initialCategory;
  final String initialRepeatType;
  final String initialRepeatDays;
  final DateTime? initialEndDate;
  final String initialPriority;
  final int initialReminderOffsetMinutes;
  final List<ChecklistItem> initialChecklist;
  final String initialNotes;
  final String? sheetTitle;
  final String? submitButtonText;
  final bool isDark;
  final void Function({
    required String title,
    required DateTime date,
    required TimeOfDay time,
    required String category,
    required String repeatType,
    required String repeatDays,
    required DateTime? endDate,
    required String priority,
    required int reminderOffsetMinutes,
    required List<ChecklistItem> checklist,
    required String notes,
  })
  onSubmit;

  const SetReminderSheet({
    super.key,
    required this.initialTitle,
    this.initialDate,
    required this.initialTime,
    required this.initialCategory,
    this.initialRepeatType = 'none',
    this.initialRepeatDays = '',
    this.initialEndDate,
    this.initialPriority = 'medium',
    this.initialReminderOffsetMinutes = 0,
    this.initialChecklist = const [],
    this.initialNotes = '',
    this.sheetTitle,
    this.submitButtonText,
    required this.isDark,
    required this.onSubmit,
  });

  static Future<void> show(
    BuildContext context, {
    required String initialTitle,
    DateTime? initialDate,
    required TimeOfDay initialTime,
    required String initialCategory,
    String initialRepeatType = 'none',
    String initialRepeatDays = '',
    DateTime? initialEndDate,
    String initialPriority = 'medium',
    int initialReminderOffsetMinutes = 0,
    List<ChecklistItem> initialChecklist = const [],
    String initialNotes = '',
    String? sheetTitle,
    String? submitButtonText,
    required bool isDark,
    required void Function({
      required String title,
      required DateTime date,
      required TimeOfDay time,
      required String category,
      required String repeatType,
      required String repeatDays,
      required DateTime? endDate,
      required String priority,
      required int reminderOffsetMinutes,
      required List<ChecklistItem> checklist,
      required String notes,
    })
    onSubmit,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (ctx) => SetReminderSheet(
        initialTitle: initialTitle,
        initialDate: initialDate,
        initialTime: initialTime,
        initialCategory: initialCategory,
        initialRepeatType: initialRepeatType,
        initialRepeatDays: initialRepeatDays,
        initialEndDate: initialEndDate,
        initialPriority: initialPriority,
        initialReminderOffsetMinutes: initialReminderOffsetMinutes,
        initialChecklist: initialChecklist,
        initialNotes: initialNotes,
        sheetTitle: sheetTitle,
        submitButtonText: submitButtonText,
        isDark: isDark,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<SetReminderSheet> createState() => _SetReminderSheetState();
}

class _SetReminderSheetState extends State<SetReminderSheet> {
  late TextEditingController _titleController;
  late TextEditingController _notesController;
  late TextEditingController _newChecklistController;

  late TimeOfDay _time;
  late DateTime _startDate;
  late String _category;
  late String _repeatType; // 'none', 'daily', 'weekdays', 'weekly', 'monthly'
  late Set<int> _selectedWeekdays; // 1=Mon .. 7=Sun
  late bool _hasEndDate;
  DateTime? _endDate;
  late String _priority; // 'low', 'medium', 'high', 'urgent'
  late int _reminderOffsetMinutes; // 0, 5, 15, 30, 60, 1440
  late List<ChecklistItem> _checklist;

  static const List<String> _categories = [
    'Personal',
    'Work',
    'Health',
    'Finance',
    'Important',
  ];

  static const List<Map<String, dynamic>> _repeatOptions = [
    {'type': 'none', 'label': 'Once'},
    {'type': 'daily', 'label': 'Daily'},
    {'type': 'weekdays', 'label': 'Weekdays'},
    {'type': 'weekly', 'label': 'Weekly'},
    {'type': 'monthly', 'label': 'Monthly'},
  ];

  static const List<Map<String, dynamic>> _priorityOptions = [
    {'level': 'low', 'label': 'Low', 'color': AppColors.success},
    {'level': 'medium', 'label': 'Medium', 'color': AppColors.primary},
    {'level': 'high', 'label': 'High', 'color': AppColors.focusPomodoro},
    {'level': 'urgent', 'label': 'Urgent', 'color': AppColors.error},
  ];

  static const List<Map<String, dynamic>> _leadTimeOptions = [
    {'offset': 0, 'label': 'At time'},
    {'offset': 5, 'label': '5m before'},
    {'offset': 15, 'label': '15m before'},
    {'offset': 30, 'label': '30m before'},
    {'offset': 60, 'label': '1h before'},
    {'offset': 1440, 'label': '1 day before'},
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _notesController = TextEditingController(text: widget.initialNotes);
    _newChecklistController = TextEditingController();

    _time = widget.initialTime;
    _startDate = widget.initialDate ?? DateTime.now();
    _category = widget.initialCategory;
    _repeatType = widget.initialRepeatType;

    _selectedWeekdays = widget.initialRepeatDays.isNotEmpty
        ? widget.initialRepeatDays
              .split(',')
              .map((s) => int.tryParse(s.trim()))
              .whereType<int>()
              .toSet()
        : {_startDate.weekday};

    _hasEndDate = widget.initialEndDate != null;
    _endDate = widget.initialEndDate;
    _priority = widget.initialPriority;
    _reminderOffsetMinutes = widget.initialReminderOffsetMinutes;
    _checklist = List.from(widget.initialChecklist);
    _showMoreOptions =
        widget.initialRepeatType != 'none' ||
        widget.initialReminderOffsetMinutes != 0 ||
        widget.initialNotes.trim().isNotEmpty;
  }

  late bool _showMoreOptions;

  String get _moreOptionsSummary {
    final parts = <String>[];
    final repeatLabel =
        _repeatOptions
                .where((o) => o['type'] == _repeatType)
                .firstOrNull?['label']
            as String? ??
        'Once';
    parts.add(repeatLabel);
    final leadLabel =
        _leadTimeOptions
                .where((o) => o['offset'] == _reminderOffsetMinutes)
                .firstOrNull?['label']
            as String? ??
        'At time';
    parts.add('alert $leadLabel'.toLowerCase());
    if (_notesController.text.trim().isNotEmpty) {
      parts.add('note added');
    }
    return parts.join(', ');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _newChecklistController.dispose();
    super.dispose();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Work':
        return AppColors.primary;
      case 'Health':
        return AppColors.success;
      case 'Finance':
        return AppColors.moduleMoney;
      case 'Important':
        return AppColors.error;
      case 'Personal':
      default:
        return AppColors.moduleTime;
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  String _formatDateShort(DateTime date) {
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Today';
    }
    final tomorrow = now.add(const Duration(days: 1));
    if (date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day) {
      return 'Tomorrow';
    }
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  void _addChecklistItem() {
    final text = _newChecklistController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _checklist.add(
        ChecklistItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: text,
        ),
      );
      _newChecklistController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = context.text;
    final cardBg = palette.card;
    final dividerColor = palette.divider;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 600,
            maxHeight: MediaQuery.of(context).size.height * 0.88,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: AppRadius.topXl,
              border: Border.all(color: dividerColor),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: dividerColor,
                        borderRadius: AppRadius.radiusFull,
                      ),
                    ),
                  ),
                  AppSpacing.gapH16,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.moduleTime.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: AppRadius.radiusSm,
                              ),
                              child: Icon(
                                widget.sheetTitle != null
                                    ? Icons.edit_calendar_rounded
                                    : Icons.alarm_add_rounded,
                                size: 18,
                                color: AppColors.moduleTime,
                              ),
                            ),
                            AppSpacing.gapW12,
                            Flexible(
                              child: AppText.titleLarge(
                                widget.sheetTitle ??
                                    StringConstants.setReminder,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                color: palette.heading,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        color: palette.caption,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  AppSpacing.gapH16,

                  // ── Title Input ────────────────────────────────────────────
                  AppTextField(
                    controller: _titleController,
                    label: 'Reminder title',
                    hint: StringConstants.reminderHint,
                    showExternalLabel: true,
                    autofocus: widget.initialTitle.isEmpty,
                    accentColor: AppColors.moduleTime,
                    prefixIcon: const Icon(
                      Icons.edit_note_rounded,
                      size: 19,
                      color: AppColors.moduleTime,
                    ),
                  ),
                  AppSpacing.gapH16,

                  // ── When: Start Date & Time + Quick Presets ────────────────
                  AppFieldLabel(
                    'When',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final preset in const [
                          (label: 'Today', days: 0),
                          (label: 'Tomorrow', days: 1),
                          (label: '+7d', days: 7),
                        ]) ...[
                          const SizedBox(width: 6),
                          InkWell(
                            borderRadius: AppRadius.radiusFull,
                            onTap: () {
                              final now = DateTime.now();
                              setState(() {
                                _startDate = DateTime(
                                  now.year,
                                  now.month,
                                  now.day,
                                ).add(Duration(days: preset.days));
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.moduleTime.withValues(
                                  alpha: palette.isDark ? 0.2 : 0.1,
                                ),
                                borderRadius: AppRadius.radiusFull,
                              ),
                              child: AppText.captionBold(
                                preset.label,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.moduleTime,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _startDate,
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 365),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365 * 5),
                              ),
                            );
                            if (picked != null) {
                              setState(() {
                                _startDate = picked;
                                if (_repeatType == 'weekly' &&
                                    _selectedWeekdays.isEmpty) {
                                  _selectedWeekdays = {picked.weekday};
                                }
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                            side: BorderSide(color: palette.divider),
                          ),
                          icon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 16,
                            color: AppColors.moduleTime,
                          ),
                          label: AppText.captionBold(
                            _formatDateShort(_startDate),
                            color: palette.heading,
                          ),
                        ),
                      ),
                      AppSpacing.gapW8,
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: _time,
                            );
                            if (picked != null) {
                              setState(() => _time = picked);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                            side: BorderSide(color: palette.divider),
                          ),
                          icon: const Icon(
                            Icons.access_time_rounded,
                            size: 16,
                            color: AppColors.moduleTime,
                          ),
                          label: AppText.captionBold(
                            _formatTimeOfDay(_time),
                            color: palette.heading,
                          ),
                        ),
                      ),
                    ],
                  ),
                  AppSpacing.gapH16,

                  // ── Priority ──────────────────────────────────────────────────
                  const AppFieldLabel('Priority'),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _priorityOptions.map((opt) {
                        final level = opt['level'] as String;
                        final label = opt['label'] as String;
                        final color = opt['color'] as Color;
                        final isSelected = _priority == level;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            avatar: CircleAvatar(
                              radius: 5,
                              backgroundColor: color,
                            ),
                            label: AppText(label),
                            selected: isSelected,
                            selectedColor: color.withValues(alpha: 0.18),
                            labelStyle: textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isSelected ? color : palette.caption,
                            ),
                            onSelected: (val) {
                              if (val) setState(() => _priority = level);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  AppSpacing.gapH16,

                  // ── Category ──────────────────────────────────────────────────
                  const AppFieldLabel('Category'),
                  Wrap(
                    spacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = _category == cat;
                      final catColor = _getCategoryColor(cat);
                      return ChoiceChip(
                        label: AppText(cat),
                        selected: isSelected,
                        selectedColor: catColor.withValues(alpha: 0.2),
                        labelStyle: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected ? catColor : palette.caption,
                        ),
                        onSelected: (val) {
                          if (val) setState(() => _category = cat);
                        },
                      );
                    }).toList(),
                  ),
                  AppSpacing.gapH16,

                  // ── Subtasks / Checklist Builder ──────────────────────────────
                  AppFieldLabel(
                    _checklist.isEmpty
                        ? 'Subtasks'
                        : 'Subtasks (${_checklist.length})',
                  ),
                  ..._checklist.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Checkbox(
                            value: item.isDone,
                            activeColor: AppColors.moduleTime,
                            onChanged: (val) {
                              setState(() {
                                final idx = _checklist.indexWhere(
                                  (c) => c.id == item.id,
                                );
                                if (idx != -1) {
                                  _checklist[idx] = item.copyWith(
                                    isDone: val ?? false,
                                  );
                                }
                              });
                            },
                          ),
                          Expanded(
                            child: AppText(
                              item.title,
                              style: textTheme.bodySmall?.copyWith(
                                fontSize: 13,
                                color: palette.heading,
                                decoration: item.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 16),
                            color: AppColors.error.withValues(alpha: 0.6),
                            onPressed: () {
                              setState(() {
                                _checklist.removeWhere((c) => c.id == item.id);
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _newChecklistController,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 13.5,
                            color: palette.heading,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Add a subtask...',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 11,
                            ),
                          ),
                          onSubmitted: (_) => _addChecklistItem(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: _addChecklistItem,
                        icon: const Icon(Icons.add_rounded, size: 18),
                      ),
                    ],
                  ),
                  AppSpacing.gapH16,

                  // ── Progressive Disclosure: Repeat, Alert & Notes ─────────────
                  AppInsetGroup(
                    children: [
                      AppInsetRow(
                        key: const ValueKey('reminder_more_options_toggle'),
                        icon: Icons.tune_rounded,
                        iconColor: AppColors.moduleTime,
                        title: 'Repeat, alert & notes',
                        subtitle: _moreOptionsSummary,
                        onTap: () => setState(
                          () => _showMoreOptions = !_showMoreOptions,
                        ),
                        trailing: Icon(
                          _showMoreOptions
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 20,
                          color: palette.caption,
                        ),
                      ),
                      if (_showMoreOptions)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppFieldLabel(
                                'Repeat',
                                trailing: _repeatType != 'none'
                                    ? const AppText.captionBold(
                                        'Recurring',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.moduleTime,
                                      )
                                    : null,
                              ),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: _repeatOptions.map((opt) {
                                    final type = opt['type'] as String;
                                    final label = opt['label'] as String;
                                    final isSelected = _repeatType == type;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: AppText(label),
                                        selected: isSelected,
                                        selectedColor: AppColors.moduleTime
                                            .withValues(alpha: 0.2),
                                        labelStyle: textTheme.bodySmall
                                            ?.copyWith(
                                              fontSize: 12,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? AppColors.moduleTime
                                                  : palette.caption,
                                            ),
                                        onSelected: (val) {
                                          if (val) {
                                            setState(() => _repeatType = type);
                                          }
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              if (_repeatType == 'weekly') ...[
                                AppSpacing.gapH12,
                                const AppFieldLabel('Repeat on days'),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children:
                                      [
                                        {'d': 1, 'name': 'M'},
                                        {'d': 2, 'name': 'T'},
                                        {'d': 3, 'name': 'W'},
                                        {'d': 4, 'name': 'T'},
                                        {'d': 5, 'name': 'F'},
                                        {'d': 6, 'name': 'S'},
                                        {'d': 7, 'name': 'S'},
                                      ].map((entry) {
                                        final dayNum = entry['d'] as int;
                                        final dayLabel =
                                            entry['name'] as String;
                                        final isPicked = _selectedWeekdays
                                            .contains(dayNum);
                                        return InkWell(
                                          onTap: () {
                                            setState(() {
                                              if (isPicked) {
                                                if (_selectedWeekdays.length >
                                                    1) {
                                                  _selectedWeekdays.remove(
                                                    dayNum,
                                                  );
                                                }
                                              } else {
                                                _selectedWeekdays.add(dayNum);
                                              }
                                            });
                                          },
                                          borderRadius: AppRadius.radiusFull,
                                          child: Container(
                                            width: 36,
                                            height: 36,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: isPicked
                                                  ? AppColors.moduleTime
                                                  : palette.surfaceMuted,
                                              border: Border.all(
                                                color: isPicked
                                                    ? AppColors.moduleTime
                                                    : palette.divider,
                                              ),
                                            ),
                                            child: AppText(
                                              dayLabel,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w700,
                                                    color: isPicked
                                                        ? AppColors.textWhite
                                                        : palette.heading,
                                                  ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                ),
                              ],
                              if (_repeatType != 'none') ...[
                                AppSpacing.gapH12,
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    AppText.labelMedium(
                                      'End repeat',
                                      color: palette.body,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    Row(
                                      children: [
                                        AppText(
                                          _hasEndDate
                                              ? 'Until date'
                                              : 'Forever',
                                          style: textTheme.bodySmall?.copyWith(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: palette.caption,
                                          ),
                                        ),
                                        Switch(
                                          value: _hasEndDate,
                                          activeThumbColor:
                                              AppColors.moduleTime,
                                          onChanged: (val) {
                                            setState(() {
                                              _hasEndDate = val;
                                              if (val && _endDate == null) {
                                                _endDate = _startDate.add(
                                                  const Duration(days: 30),
                                                );
                                              }
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                if (_hasEndDate)
                                  OutlinedButton.icon(
                                    onPressed: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            _endDate ??
                                            _startDate.add(
                                              const Duration(days: 30),
                                            ),
                                        firstDate: _startDate,
                                        lastDate: _startDate.add(
                                          const Duration(days: 365 * 5),
                                        ),
                                      );
                                      if (picked != null) {
                                        setState(() => _endDate = picked);
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 10,
                                      ),
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: AppRadius.radiusMd,
                                      ),
                                      side: BorderSide(color: palette.divider),
                                    ),
                                    icon: const Icon(
                                      Icons.event_busy_rounded,
                                      size: 16,
                                      color: AppColors.moduleTime,
                                    ),
                                    label: AppText.captionBold(
                                      _endDate != null
                                          ? 'Repeat until ${_formatDateShort(_endDate!)}'
                                          : 'Choose end date',
                                      color: palette.heading,
                                    ),
                                  ),
                              ],
                              AppSpacing.gapH16,
                              const AppFieldLabel('Alert before'),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: _leadTimeOptions.map((opt) {
                                    final offset = opt['offset'] as int;
                                    final label = opt['label'] as String;
                                    final isSelected =
                                        _reminderOffsetMinutes == offset;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        label: AppText(label),
                                        selected: isSelected,
                                        selectedColor: AppColors.primary
                                            .withValues(alpha: 0.2),
                                        labelStyle: textTheme.bodySmall
                                            ?.copyWith(
                                              fontSize: 12,
                                              fontWeight: isSelected
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: isSelected
                                                  ? AppColors.primary
                                                  : palette.caption,
                                            ),
                                        onSelected: (val) {
                                          if (val) {
                                            setState(
                                              () => _reminderOffsetMinutes =
                                                  offset,
                                            );
                                          }
                                        },
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              AppSpacing.gapH16,
                              AppTextField(
                                controller: _notesController,
                                label: 'Notes (optional)',
                                hint: 'Add extra context or details...',
                                showExternalLabel: true,
                                maxLines: 2,
                                accentColor: AppColors.moduleTime,
                                onChanged: (_) => setState(() {}),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  AppSpacing.gapH20,

                  // ── Submit Button ─────────────────────────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: () {
                        final title = _titleController.text.trim();
                        if (title.isEmpty) {
                          SnackbarUtils.showMessage(
                            context,
                            'Please enter a reminder title.',
                          );
                          return;
                        }

                        final repeatDaysStr = _repeatType == 'weekly'
                            ? (_selectedWeekdays.toList()..sort()).join(',')
                            : '';

                        final finalEndDate = _hasEndDate ? _endDate : null;

                        widget.onSubmit(
                          title: title,
                          date: _startDate,
                          time: _time,
                          category: _category,
                          repeatType: _repeatType,
                          repeatDays: repeatDaysStr,
                          endDate: finalEndDate,
                          priority: _priority,
                          reminderOffsetMinutes: _reminderOffsetMinutes,
                          checklist: _checklist,
                          notes: _notesController.text.trim(),
                        );
                        Navigator.of(context).pop();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.moduleTime,
                        foregroundColor: AppColors.textWhite,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.radiusMd,
                        ),
                      ),
                      icon: const Icon(
                        Icons.check_rounded,
                        color: AppColors.textWhite,
                      ),
                      label: AppText.labelLarge(
                        widget.submitButtonText ?? StringConstants.setReminder,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
