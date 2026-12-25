import 'dart:async';

import 'package:flutter/material.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/monitoring/app_monitor.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_cross_link_chip.dart';
import '../../../../di/injection_container.dart';
import '../../../money/domain/entities/money_category.dart';
import '../../../money/domain/usecases/manage_transactions_usecase.dart';
import '../../../notes/domain/usecases/manage_notes_usecases.dart';
import '../../../planner/domain/usecases/manage_planner_items_usecase.dart';
import '../../../planner/presentation/bloc/planner_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/widgets/profile_settings_sheet.dart';
import '../../../quick_capture/domain/entities/quick_capture_entities.dart';
import '../../../today_hub/domain/usecases/get_habits_usecase.dart';
import '../../../today_hub/domain/usecases/toggle_habit_usecase.dart';
import '../../../today_hub/presentation/widgets/context_bundle_sheet.dart';
import '../../domain/entities/command_palette_entry_entity.dart';
import '../../domain/services/omnibar_command_evaluator.dart';
import '../bloc/command_palette_bloc.dart';
import 'command_palette_filter_bar.dart';
import 'command_palette_result_tile.dart';

/// Raycast / Linear (`⌘K`) / Things 3 inspired Universal Command Palette &
/// Cross-Module Spotlight Search, powered by [CommandPaletteBloc].
class GlobalCommandPaletteSheet extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<QuickCaptureMode> onOpenQuickCapture;

  const GlobalCommandPaletteSheet({
    super.key,
    required this.onNavigateTab,
    required this.onOpenQuickCapture,
  });

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<int> onNavigateTab,
    required ValueChanged<QuickCaptureMode> onOpenQuickCapture,
  }) {
    HapticFeedback.selectionClick();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.card,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.topXl),
      builder: (_) => GlobalCommandPaletteSheet(
        onNavigateTab: onNavigateTab,
        onOpenQuickCapture: onOpenQuickCapture,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CommandPaletteBloc>(
      create: (_) => sl<CommandPaletteBloc>()..add(const LoadCommandPalette()),
      child: _CommandPaletteView(
        onNavigateTab: onNavigateTab,
        onOpenQuickCapture: onOpenQuickCapture,
      ),
    );
  }
}

class _CommandPaletteView extends StatefulWidget {
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<QuickCaptureMode> onOpenQuickCapture;

  const _CommandPaletteView({
    required this.onNavigateTab,
    required this.onOpenQuickCapture,
  });

  @override
  State<_CommandPaletteView> createState() => _CommandPaletteViewState();
}

class _CommandPaletteViewState extends State<_CommandPaletteView> {
  static const OmnibarCommandEvaluator _evaluator = OmnibarCommandEvaluator();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _prefillSyntax(CommandPaletteBloc bloc, String prefix) {
    _searchController.text = prefix;
    _searchController.selection = TextSelection.collapsed(
      offset: prefix.length,
    );
    bloc.add(UpdateCommandPaletteQuery(prefix));
  }

  Future<void> _executeOmnibarAction(OmnibarActionMatch match) async {
    unawaited(HapticFeedback.mediumImpact());
    final rootNav = Navigator.of(context);
    final hostCtx = rootNav.context;

    switch (match.kind) {
      case OmnibarIntentKind.mathResult:
        final val = match.mathFormattedValue ?? '';
        await Clipboard.setData(ClipboardData(text: val));
        if (!mounted) return;
        SnackbarUtils.showSuccess(context, 'Copied $val to clipboard');
        return;

      case OmnibarIntentKind.switchTheme:
        if (sl.isRegistered<ProfileBloc>() && match.themeMode != null) {
          sl<ProfileBloc>().add(ChangeThemeModePreference(match.themeMode!));
        }
        rootNav.pop();
        if (hostCtx.mounted) {
          SnackbarUtils.showSuccess(
            hostCtx,
            'Switched to ${match.themeMode} theme',
          );
        }
        return;

      case OmnibarIntentKind.openContext:
        final tag = match.contextTag ?? '@Market';
        rootNav.pop();
        if (hostCtx.mounted) {
          unawaited(ContextBundleSheet.show(hostCtx, initialContext: tag));
        }
        return;

      case OmnibarIntentKind.startFocus:
        rootNav.pop();
        widget.onNavigateTab(1);
        return;

      case OmnibarIntentKind.logExpense:
        final amount = match.amount ?? 0;
        final title = match.itemTitle ?? 'Quick Expense';
        final cat = MoneyCategory.resolve(match.categoryKey ?? 'other');
        if (sl.isRegistered<AddTransactionUseCase>() && amount > 0) {
          await sl<AddTransactionUseCase>()(
            title: title,
            category: cat.key,
            amount: amount,
            mode: 'UPI',
            iconCodePoint: cat.icon.codePoint,
            type: 'expense',
            date: DateTime.now(),
            note: 'Logged via ⌘K Omnibar',
          );
        }
        if (sl.isRegistered<WorkspaceSyncBus>()) {
          sl<WorkspaceSyncBus>().notify(const {
            WorkspaceDomain.money,
          }, origin: 'omnibar');
        }
        if (!mounted) return;
        rootNav.pop();
        if (hostCtx.mounted) {
          SnackbarUtils.showSuccess(
            hostCtx,
            'Logged $title (${CurrencyUtils.format(amount)})',
          );
        }
        return;

      case OmnibarIntentKind.createTask:
        final title = match.itemTitle ?? 'Reminder';
        final date = match.targetDate ?? DateTime.now();
        final isoDate = date.toIso8601String().substring(0, 10);
        final timeStr = match.timeLabel ?? '09:00 AM';
        if (sl.isRegistered<AddPlannerItemUseCase>()) {
          await sl<AddPlannerItemUseCase>()(
            title: title,
            date: isoDate,
            startTime: timeStr,
            category: 'Personal',
            colorValue: AppColors.moduleTime.toARGB32(),
            iconCodePoint: Icons.notifications_active_outlined.codePoint,
            notes: 'Created via ⌘K Omnibar',
          );
        }
        if (sl.isRegistered<NotificationService>() &&
            date.isAfter(DateTime.now())) {
          try {
            await sl<NotificationService>().scheduleNotification(
              id: PlannerBloc.reminderNotificationId(
                title: title,
                isoDate: isoDate,
                startTime: timeStr,
              ),
              title: 'Reminder: $title',
              body: 'Scheduled for $timeStr',
              scheduledDate: date,
            );
          } catch (_) {}
        }
        if (sl.isRegistered<WorkspaceSyncBus>()) {
          sl<WorkspaceSyncBus>().notify(const {
            WorkspaceDomain.planner,
          }, origin: 'omnibar');
        }
        if (!mounted) return;
        rootNav.pop();
        if (hostCtx.mounted) {
          SnackbarUtils.showSuccess(hostCtx, 'Saved reminder "$title"');
        }
        return;

      case OmnibarIntentKind.createNote:
        final body = match.itemTitle ?? '';
        final tag = match.contextTag ?? '';
        if (sl.isRegistered<AddNoteUseCase>() && body.isNotEmpty) {
          await sl<AddNoteUseCase>()(
            title: body.length > 36 ? '${body.substring(0, 36)}…' : body,
            content: body,
            colorValue: AppColors.moduleNotes.toARGB32(),
            tags: tag,
          );
        }
        if (sl.isRegistered<WorkspaceSyncBus>()) {
          sl<WorkspaceSyncBus>().notify(const {
            WorkspaceDomain.notes,
          }, origin: 'omnibar');
        }
        if (!mounted) return;
        rootNav.pop();
        if (hostCtx.mounted) {
          SnackbarUtils.showSuccess(hostCtx, 'Note saved');
        }
        return;

      case OmnibarIntentKind.toggleHabit:
        final keyword = (match.itemTitle ?? '').toLowerCase();
        String? matchedTitle;
        if (sl.isRegistered<GetHabitsUseCase>() &&
            sl.isRegistered<ToggleHabitUseCase>()) {
          final habits = await sl<GetHabitsUseCase>()();
          final target = habits
              .where((h) => h.title.toLowerCase().contains(keyword))
              .firstOrNull;
          if (target != null) {
            await sl<ToggleHabitUseCase>()(target.id);
            matchedTitle = target.title;
            if (sl.isRegistered<WorkspaceSyncBus>()) {
              sl<WorkspaceSyncBus>().notify(const {
                WorkspaceDomain.habits,
              }, origin: 'omnibar');
            }
          }
        }
        if (!mounted) return;
        if (matchedTitle == null) {
          SnackbarUtils.showInfo(
            context,
            'No habit found matching "${match.itemTitle}"',
          );
          return;
        }
        rootNav.pop();
        if (hostCtx.mounted) {
          SnackbarUtils.showSuccess(hostCtx, 'Updated "$matchedTitle"');
        }
        return;
    }
  }

  QuickCaptureMode? _resolveCaptureMode(String? modeName) {
    return switch (modeName) {
      'text' => QuickCaptureMode.text,
      'voice' => QuickCaptureMode.voice,
      'scan' => QuickCaptureMode.scan,
      _ => null,
    };
  }

  void _handleSelectEntry(CommandPaletteEntryEntity entry) {
    HapticFeedback.mediumImpact();
    final navContext = Navigator.of(context).context;
    Navigator.of(context).pop();
    if (entry.id == 'cmd_profile') {
      ProfileSettingsSheet.show(navContext);
      return;
    }
    final mode = _resolveCaptureMode(entry.captureModeName);
    if (mode != null) {
      widget.onOpenQuickCapture(mode);
      return;
    }
    final tab = entry.targetTabIndex;
    if (tab != null) widget.onNavigateTab(tab);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mediaQuery = MediaQuery.of(context);
    final bloc = context.read<CommandPaletteBloc>();

    return BlocBuilder<CommandPaletteBloc, CommandPaletteState>(
      builder: (context, state) {
        final filtered = state.filteredEntries;
        final liveAction = _evaluator.evaluate(state.query);

        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.86),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.pageGutter,
              AppSpacing.md,
              AppSpacing.pageGutter,
              mediaQuery.viewInsets.bottom + AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag Handle
                Center(
                  child: Container(
                    width: AppSpacing.xxxl,
                    height: AppSpacing.xxs,
                    decoration: BoxDecoration(
                      color: palette.border,
                      borderRadius: AppRadius.radiusFull,
                    ),
                  ),
                ),
                AppSpacing.gapH12,

                _PaletteHeader(totalIndexed: state.allEntries.length),
                AppSpacing.gapH12,

                // 44px Spotlight Search Input
                Container(
                  height: AppSpacing.xxxl + AppSpacing.xxs,
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: AppRadius.borderMd,
                    border: Border.all(color: palette.border),
                  ),
                  child: TextField(
                    key: const ValueKey('command_palette_search_input'),
                    controller: _searchController,
                    onChanged: (val) =>
                        bloc.add(UpdateCommandPaletteQuery(val)),
                    onSubmitted: (_) {
                      if (liveAction != null) {
                        unawaited(_executeOmnibarAction(liveAction));
                      } else if (filtered.isNotEmpty) {
                        _handleSelectEntry(filtered.first);
                      }
                    },
                    style: context.text.bodyMedium?.copyWith(
                      color: palette.heading,
                    ),
                    decoration: InputDecoration(
                      filled: false,
                      hintText: StringConstants.commandPaletteHint,
                      hintStyle: context.text.bodySmall?.copyWith(
                        color: palette.caption,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: AppSpacing.lg,
                        color: palette.caption,
                      ),
                      suffixIcon: state.query.isNotEmpty
                          ? IconButton(
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                _searchController.clear();
                                bloc.add(const ClearCommandPaletteQuery());
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                size: AppSpacing.md,
                                color: palette.caption,
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                    ),
                  ),
                ),
                AppSpacing.gapH8,
                if (state.query.trim().isEmpty) ...[
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        AppCrossLinkChip(
                          icon: Icons.payments_outlined,
                          label: '/pay',
                          accentColor: AppColors.moduleMoney,
                          onTap: () => _prefillSyntax(bloc, '/pay '),
                        ),
                        const SizedBox(width: 6),
                        AppCrossLinkChip(
                          icon: Icons.add_alert_outlined,
                          label: '/task',
                          accentColor: AppColors.moduleTime,
                          onTap: () => _prefillSyntax(bloc, '/task '),
                        ),
                        const SizedBox(width: 6),
                        AppCrossLinkChip(
                          icon: Icons.check_circle_outline_rounded,
                          label: '/habit',
                          accentColor: AppColors.primary,
                          onTap: () => _prefillSyntax(bloc, '/habit '),
                        ),
                        const SizedBox(width: 6),
                        AppCrossLinkChip(
                          icon: Icons.calculate_outlined,
                          label: '= math',
                          accentColor: AppColors.primary,
                          onTap: () => _prefillSyntax(bloc, '= '),
                        ),
                        const SizedBox(width: 6),
                        AppCrossLinkChip(
                          icon: Icons.layers_outlined,
                          label: '@Market',
                          accentColor: AppColors.moduleNotes,
                          onTap: () => _prefillSyntax(bloc, '@Market'),
                        ),
                      ],
                    ),
                  ),
                  AppSpacing.gapH8,
                ],
                if (liveAction != null) ...[
                  _OmnibarActionPreviewCard(
                    match: liveAction,
                    onExecute: () => _executeOmnibarAction(liveAction),
                  ),
                  AppSpacing.gapH12,
                ],

                // 36px Module Filter Pills with Counts
                CommandPaletteFilterBar(
                  selectedModule: state.selectedModule,
                  moduleCounts: state.moduleCounts,
                  onSelectModule: (mod) =>
                      bloc.add(SelectCommandPaletteModule(mod)),
                ),
                AppSpacing.gapH12,

                if (state.status.isSuccess && state.isPartial) ...[
                  _PartialIndexBanner(failedModules: state.failedModules),
                  AppSpacing.gapH8,
                ],

                // Results
                Flexible(
                  child: switch (state.status) {
                    _ when state.status.isBusy => const Center(
                      child: Padding(
                        padding: AppSpacing.edgeInsetsAllXl,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    _ when state.status.isFailure => () {
                      final friendly = AppMonitor.toUserFriendlyError(
                        state.failure,
                        fallbackAction: 'search your workspace',
                      );
                      return _PaletteMessageCard(
                        icon: friendly.icon,
                        iconColor: friendly.accentColor,
                        title: friendly.title,
                        subtitle: friendly.message,
                        actionLabel: friendly.actionLabel,
                        onAction: () => bloc.add(const LoadCommandPalette()),
                      );
                    }(),
                    _ when filtered.isEmpty && liveAction != null =>
                      const SizedBox.shrink(),
                    _ when filtered.isEmpty => const _PaletteMessageCard(
                      icon: Icons.search_off_rounded,
                      iconColor: AppColors.primary,
                      title: StringConstants.commandPaletteEmptyTitle,
                      subtitle: StringConstants.commandPaletteEmptySubtitle,
                    ),
                    _ => ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          Divider(height: 1, color: palette.border),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return CommandPaletteResultTile(
                          key: ValueKey(item.id),
                          entry: item,
                          onTap: () => _handleSelectEntry(item),
                        );
                      },
                    ),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PaletteHeader extends StatelessWidget {
  final int totalIndexed;

  const _PaletteHeader({required this.totalIndexed});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        Container(
          width: AppSpacing.xxl,
          height: AppSpacing.xxl,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: AppRadius.borderSm,
          ),
          child: const Icon(
            Icons.terminal_rounded,
            size: AppSpacing.md,
            color: AppColors.primary,
          ),
        ),
        AppSpacing.gapW12,
        Expanded(
          child: AppText(
            StringConstants.commandPaletteTitle,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: palette.heading,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xxxs,
          ),
          decoration: BoxDecoration(
            color: palette.surfaceMuted,
            borderRadius: AppRadius.borderSm,
            border: Border.all(color: palette.border),
          ),
          child: AppText.monoCode(
            '${StringConstants.commandPaletteShortcutPrefix} • $totalIndexed ${StringConstants.commandPaletteIndexedSuffix}',
            color: palette.caption,
          ),
        ),
      ],
    );
  }
}

class _PartialIndexBanner extends StatelessWidget {
  final List<String> failedModules;

  const _PartialIndexBanner({required this.failedModules});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: AppRadius.borderSm,
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: AppSpacing.md,
            color: AppColors.warning,
          ),
          AppSpacing.gapW8,
          Expanded(
            child: AppText(
              '${StringConstants.partialIndexWarning}: ${failedModules.join(', ')}',
              style: context.text.bodySmall?.copyWith(
                color: context.palette.body,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteMessageCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _PaletteMessageCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      width: double.infinity,
      padding: AppSpacing.edgeInsetsAllXl,
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: palette.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppSpacing.xxl, color: iconColor),
          AppSpacing.gapH8,
          AppText(
            title,
            textAlign: TextAlign.center,
            style: context.text.titleSmall?.copyWith(
              color: palette.heading,
              fontWeight: FontWeight.w700,
            ),
          ),
          AppSpacing.gapH4,
          AppText(
            subtitle,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(color: palette.caption),
          ),
          if (actionLabel != null && onAction != null) ...[
            AppSpacing.gapH12,
            OutlinedButton.icon(
              key: const ValueKey('command_palette_retry'),
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded, size: AppSpacing.md),
              label: AppText(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class _OmnibarActionPreviewCard extends StatelessWidget {
  final OmnibarActionMatch match;
  final VoidCallback onExecute;

  const _OmnibarActionPreviewCard({
    required this.match,
    required this.onExecute,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      key: const ValueKey('omnibar_instant_action_card'),
      color: AppColors.transparent,
      child: InkWell(
        onTap: onExecute,
        borderRadius: AppRadius.borderMd,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: match.accentColor.withValues(
              alpha: palette.isDark ? 0.16 : 0.08,
            ),
            borderRadius: AppRadius.borderMd,
            border: Border.all(
              color: match.accentColor.withValues(
                alpha: palette.isDark ? 0.45 : 0.30,
              ),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: match.accentColor.withValues(
                    alpha: palette.isDark ? 0.24 : 0.14,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(match.icon, size: 18, color: match.accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.titleSmall(
                      match.title,
                      color: palette.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    AppText.caption(
                      match.subtitle,
                      color: palette.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: match.accentColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: AppText.captionBold(
                  match.actionLabel,
                  color: AppColors.textWhite,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
