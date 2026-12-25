import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../../../money/domain/entities/money_category.dart';
import '../../../money/domain/usecases/get_transactions_and_budget_usecase.dart';
import '../../../money/domain/usecases/manage_transactions_usecase.dart';
import '../../../notes/domain/entities/note_entity.dart';
import '../../../notes/domain/usecases/get_notes_usecase.dart';
import '../../../notes/domain/usecases/manage_notes_usecases.dart';
import '../../../planner/domain/entities/planner_item_entity.dart';
import '../../../planner/domain/usecases/get_planner_items_usecase.dart';
import '../../../planner/domain/usecases/manage_planner_items_usecase.dart';

/// Cross-module "Going Out" Context Mode HUD (@Market, @Office, @Home, @Travel).
///
/// Aggregates matching Notes, interactive checklist lines, pending Planner
/// tasks, and a 1-tap contextual expense logger onto a single focused screen.
class ContextBundleSheet extends StatefulWidget {
  final String initialContext;

  const ContextBundleSheet({super.key, this.initialContext = '@Market'});

  static Future<void> show(
    BuildContext context, {
    String initialContext = '@Market',
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => ContextBundleSheet(initialContext: initialContext),
    );
  }

  @override
  State<ContextBundleSheet> createState() => _ContextBundleSheetState();
}

class _ContextBundleSheetState extends State<ContextBundleSheet> {
  static const List<String> _contexts = [
    '@Market',
    '@Office',
    '@Home',
    '@Travel',
  ];

  late String _activeContext = _normalizeTag(widget.initialContext);
  List<NoteEntity> _allNotes = const [];
  List<PlannerItemEntity> _allTasks = const [];
  DailySpendSnapshot? _spend;
  bool _loading = true;

  final TextEditingController _expenseTitleCtrl = TextEditingController();
  final TextEditingController _expenseAmountCtrl = TextEditingController();

  static String _normalizeTag(String raw) {
    final trimmed = raw.trim();
    for (final c in _contexts) {
      if (c.toLowerCase() == trimmed.toLowerCase() ||
          c.substring(1).toLowerCase() == trimmed.toLowerCase()) {
        return c;
      }
    }
    return '@Market';
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadBundle());
  }

  @override
  void dispose() {
    _expenseTitleCtrl.dispose();
    _expenseAmountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadBundle() async {
    try {
      final notes = sl.isRegistered<GetNotesUseCase>()
          ? await sl<GetNotesUseCase>()()
          : const <NoteEntity>[];
      final tasks = sl.isRegistered<GetPlannerItemsUseCase>()
          ? await sl<GetPlannerItemsUseCase>()('all')
          : const <PlannerItemEntity>[];
      final spend = sl.isRegistered<GetDailySpendSnapshotUseCase>()
          ? await sl<GetDailySpendSnapshotUseCase>()()
          : null;

      if (!mounted) return;
      setState(() {
        _allNotes = notes;
        _allTasks = tasks;
        _spend = spend;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  List<String> _keywordsForContext(String tag) {
    return switch (tag) {
      '@Market' => [
        '@market',
        'market',
        'grocery',
        'groceries',
        'buy',
        'shop',
        'shopping',
        'milk',
        'charger',
      ],
      '@Office' => [
        '@office',
        'office',
        'work',
        'standup',
        'meeting',
        'client',
        'deploy',
        'review',
        'sprint',
      ],
      '@Home' => [
        '@home',
        'home',
        'bill',
        'electricity',
        'rent',
        'repair',
        'family',
        'personal',
      ],
      '@Travel' => [
        '@travel',
        'travel',
        'flight',
        'trip',
        'cab',
        'hotel',
        'pack',
        'ticket',
      ],
      _ => [tag.toLowerCase()],
    };
  }

  MoneyCategory _categoryForContext(String tag) {
    return switch (tag) {
      '@Market' => MoneyCategory.shopping,
      '@Office' => MoneyCategory.food,
      '@Home' => MoneyCategory.bills,
      '@Travel' => MoneyCategory.travel,
      _ => MoneyCategory.other,
    };
  }

  List<NoteEntity> get _matchingNotes {
    final keywords = _keywordsForContext(_activeContext);
    final bareTag = _activeContext.toLowerCase();
    final withoutAt = bareTag.substring(1);
    return _allNotes.where((note) {
      final hasExplicitTag = note.tags.any((t) {
        final lower = t.trim().toLowerCase();
        return lower == bareTag || lower == withoutAt;
      });
      if (hasExplicitTag) return true;
      final haystack = '${note.title} ${note.content}'.toLowerCase();
      return keywords.any(haystack.contains);
    }).toList();
  }

  List<PlannerItemEntity> get _matchingTasks {
    final keywords = _keywordsForContext(_activeContext);
    return _allTasks.where((task) {
      if (task.isDone) return false;
      final haystack = '${task.title} ${task.notes} ${task.category}'
          .toLowerCase();
      return keywords.any(haystack.contains);
    }).toList();
  }

  Future<void> _toggleTask(PlannerItemEntity task) async {
    if (!sl.isRegistered<TogglePlannerItemUseCase>()) return;
    unawaited(HapticFeedback.lightImpact());
    await sl<TogglePlannerItemUseCase>()(task.id, targetDate: 'all');
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.planner,
      }, origin: 'context_bundle');
    }
    await _loadBundle();
  }

  Future<void> _toggleNoteChecklistLine(NoteEntity note, int lineIndex) async {
    if (!sl.isRegistered<UpdateNoteUseCase>()) return;
    final lines = note.content.split('\n');
    if (lineIndex < 0 || lineIndex >= lines.length) return;
    final line = lines[lineIndex];
    if (line.trimLeft().startsWith('[ ] ')) {
      lines[lineIndex] = line.replaceFirst('[ ] ', '[x] ');
    } else if (line.trimLeft().startsWith('[x] ') ||
        line.trimLeft().startsWith('[X] ')) {
      lines[lineIndex] = line
          .replaceFirst('[x] ', '[ ] ')
          .replaceFirst('[X] ', '[ ] ');
    } else {
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    await sl<UpdateNoteUseCase>()(
      note.id,
      title: note.title,
      content: lines.join('\n'),
      colorValue: note.colorValue,
      tags: note.tags.join(','),
      isPinned: note.isPinned,
    );
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.notes,
      }, origin: 'context_bundle');
    }
    await _loadBundle();
  }

  Future<void> _logContextualExpense() async {
    final amount = double.tryParse(_expenseAmountCtrl.text.trim());
    if (amount == null || amount <= 0 || !amount.isFinite) {
      SnackbarUtils.showError(context, 'Enter a valid amount');
      return;
    }
    final title = _expenseTitleCtrl.text.trim().isEmpty
        ? '${_activeContext.substring(1)} expense'
        : _expenseTitleCtrl.text.trim();
    final cat = _categoryForContext(_activeContext);

    if (sl.isRegistered<AddTransactionUseCase>()) {
      await sl<AddTransactionUseCase>()(
        title: title,
        category: cat.key,
        amount: amount,
        mode: 'UPI',
        iconCodePoint: cat.icon.codePoint,
        type: 'expense',
        date: DateTime.now(),
        note: 'Logged in $_activeContext Context Mode',
      );
    }
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.money,
      }, origin: 'context_bundle');
    }
    _expenseTitleCtrl.clear();
    _expenseAmountCtrl.clear();
    await _loadBundle();
    if (!mounted) return;
    SnackbarUtils.showSuccess(
      context,
      'Logged $title (${CurrencyUtils.format(amount)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final media = MediaQuery.of(context);
    final notes = _matchingNotes;
    final tasks = _matchingTasks;
    final remainingSafe = (_spend != null && _spend!.dailySafeLimit > 0)
        ? (_spend!.dailySafeLimit - _spend!.spentToday).clamp(
            0.0,
            _spend!.dailySafeLimit,
          )
        : null;

    return Container(
      key: const ValueKey('context_bundle_sheet'),
      constraints: BoxConstraints(maxHeight: media.size.height * 0.88),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.xs,
        AppSpacing.pageGutter,
        AppSpacing.md + media.viewInsets.bottom + media.padding.bottom,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.topXl,
        border: Border.all(color: palette.border),
      ),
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
                  color: AppColors.moduleNotes.withValues(
                    alpha: palette.isDark ? 0.22 : 0.12,
                  ),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.layers_rounded,
                  size: 19,
                  color: AppColors.moduleNotes,
                ),
              ),
              AppSpacing.gapW12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.titleMedium(
                      'Context Mode Bundle',
                      color: palette.heading,
                    ),
                    const SizedBox(height: 2),
                    AppText.caption(
                      remainingSafe != null
                          ? 'Tasks, checklists & ${CurrencyUtils.format(remainingSafe, decimals: 0)} safe spend today'
                          : 'Unified tasks, notes, and quick expense log',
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
            selected: _activeContext,
            accentColor: AppColors.moduleNotes,
            onChanged: (next) => setState(() => _activeContext = next),
            options: const [
              AppSegmentOption(value: '@Market', label: '@Market'),
              AppSegmentOption(value: '@Office', label: '@Office'),
              AppSegmentOption(value: '@Home', label: '@Home'),
              AppSegmentOption(value: '@Travel', label: '@Travel'),
            ],
          ),
          AppSpacing.gapH12,
          Flexible(
            child: _loading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (tasks.isEmpty && notes.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            decoration: BoxDecoration(
                              color: palette.surfaceMuted,
                              borderRadius: AppRadius.radiusMd,
                              border: Border.all(color: palette.divider),
                            ),
                            child: AppText.bodySmall(
                              'No open tasks or tagged notes for $_activeContext yet. Tag any note or reminder with $_activeContext to bundle it here.',
                              color: palette.caption,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        if (tasks.isNotEmpty) ...[
                          AppText.titleSmall(
                            'Pending tasks (${tasks.length})',
                            color: palette.heading,
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              color: palette.surfaceMuted,
                              borderRadius: AppRadius.radiusMd,
                              border: Border.all(color: palette.divider),
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < tasks.length; i++) ...[
                                  InkWell(
                                    onTap: () => _toggleTask(tasks[i]),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons
                                                .radio_button_unchecked_rounded,
                                            size: 19,
                                            color: AppColors.moduleTime,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                AppText.bodyMedium(
                                                  tasks[i].title,
                                                  fontWeight: FontWeight.w600,
                                                  color: palette.heading,
                                                ),
                                                AppText.caption(
                                                  '${tasks[i].dateDisplay}${tasks[i].startTime != null ? " · ${tasks[i].startTime}" : ""}',
                                                  color: palette.caption,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (i < tasks.length - 1)
                                    Divider(height: 1, color: palette.divider),
                                ],
                              ],
                            ),
                          ),
                          AppSpacing.gapH12,
                        ],
                        if (notes.isNotEmpty) ...[
                          AppText.titleSmall(
                            'Notes & checklists (${notes.length})',
                            color: palette.heading,
                          ),
                          const SizedBox(height: 8),
                          for (final note in notes) ...[
                            Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: palette.surfaceMuted,
                                borderRadius: AppRadius.radiusMd,
                                border: Border.all(color: palette.divider),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText.titleSmall(
                                    note.title.isEmpty
                                        ? 'Untitled note'
                                        : note.title,
                                    color: palette.heading,
                                  ),
                                  const SizedBox(height: 6),
                                  ..._buildNoteLines(context, note),
                                ],
                              ),
                            ),
                          ],
                        ],
                        AppSpacing.gapH8,
                        // Quick Contextual Expense Strip
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: palette.surfaceMuted,
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(color: palette.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText.captionBold(
                                'Quick $_activeContext expense',
                                color: palette.heading,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: TextField(
                                      key: const ValueKey(
                                        'context_expense_title_input',
                                      ),
                                      controller: _expenseTitleCtrl,
                                      style: text.bodySmall?.copyWith(
                                        color: palette.heading,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Item or merchant',
                                        isDense: true,
                                        filled: true,
                                        fillColor: palette.card,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                          borderSide: BorderSide(
                                            color: palette.border,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      key: const ValueKey(
                                        'context_expense_amount_input',
                                      ),
                                      controller: _expenseAmountCtrl,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      style: text.bodySmall?.copyWith(
                                        color: palette.heading,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: 'Amount',
                                        isDense: true,
                                        filled: true,
                                        fillColor: palette.card,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 10,
                                            ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            9,
                                          ),
                                          borderSide: BorderSide(
                                            color: palette.border,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  FilledButton(
                                    key: const ValueKey(
                                      'context_log_expense_btn',
                                    ),
                                    onPressed: _logContextualExpense,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.moduleMoney,
                                      foregroundColor: AppColors.textWhite,
                                      minimumSize: const Size(0, 38),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                    ),
                                    child: const AppText('Log'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildNoteLines(BuildContext context, NoteEntity note) {
    final palette = context.palette;
    final lines = note.content.split('\n');
    final widgets = <Widget>[];
    for (var i = 0; i < lines.length; i++) {
      final raw = lines[i];
      final trimmed = raw.trimLeft();
      if (trimmed.isEmpty) continue;
      final isTodoOpen = trimmed.startsWith('[ ] ');
      final isTodoDone =
          trimmed.startsWith('[x] ') || trimmed.startsWith('[X] ');
      if (isTodoOpen || isTodoDone) {
        final label = trimmed.substring(4);
        widgets.add(
          InkWell(
            onTap: () => _toggleNoteChecklistLine(note, i),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(
                    isTodoDone
                        ? Icons.check_box_rounded
                        : Icons.check_box_outline_blank_rounded,
                    size: 17,
                    color: isTodoDone ? AppColors.success : palette.caption,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppText.bodySmall(
                      label,
                      color: isTodoDone ? palette.caption : palette.body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: AppText.bodySmall(
              trimmed,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              color: palette.body,
            ),
          ),
        );
      }
    }
    return widgets;
  }
}
