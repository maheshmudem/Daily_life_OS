import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/backup/workspace_backup_service.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/monitoring/app_monitor.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../di/injection_container.dart';
import '../../../account/presentation/widgets/account_entry_card.dart';
import '../../../money/presentation/bloc/money_bloc.dart';
import '../../../notes/presentation/bloc/notes_bloc.dart';
import '../../../planner/presentation/bloc/planner_bloc.dart';
import '../../../today_hub/presentation/bloc/today_hub_bloc.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/automations_card.dart';
import '../widgets/user_avatar_widget.dart';

/// Full-screen Profile & Settings hub modeled on calm grouped OS settings.
///
/// Replaces the cramped 1,600-line bottom sheet with a clear hierarchy:
/// 1. Hero identity header + inline optional local-server Account card
/// 2. Appearance & Dark Mode (single toggle + 3-way segmented selector)
/// 3. Identity & Avatar (2x3 unclipped preset grid + display name/role)
/// 4. Regional & Focus (3x2 currency grid fixing "AED AED" + deep-work goal)
/// 5. Today Hub layout & Quick-Access controls
/// 6. Data, JSON backups & App Care support summary
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<ProfileBloc>.value(
          value: sl<ProfileBloc>(),
          child: const ProfilePage(),
        ),
      ),
    );
  }

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _taglineController;

  @override
  void initState() {
    super.initState();
    final current = sl<ProfileBloc>().state.profile;
    _nameController = TextEditingController(text: current.displayName);
    _taglineController = TextEditingController(text: current.tagline);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _taglineController.dispose();
    super.dispose();
  }

  void _saveIdentity(BuildContext context, UserProfileEntity current) {
    if (current.enableHapticFeedback) {
      unawaited(HapticFeedback.lightImpact());
    }
    final nextName = _nameController.text.trim();
    context.read<ProfileBloc>().add(
      UpdateProfileIdentity(
        displayName: nextName,
        tagline: _taglineController.text.trim(),
      ),
    );
    FocusScope.of(context).unfocus();
    SnackbarUtils.showSuccess(
      context,
      '${StringConstants.profileSavedMessage}: ${nextName.isEmpty ? 'Aarav' : nextName}',
    );
  }

  Future<void> _copyWorkspaceBackupSummary(
    BuildContext context,
    UserProfileEntity profile,
  ) async {
    final buffer = StringBuffer()
      ..writeln('═══════════════════════════════════════════')
      ..writeln('  DAILY LIFE OS — WORKSPACE BACKUP SUMMARY')
      ..writeln('═══════════════════════════════════════════')
      ..writeln('Owner      : ${profile.displayName} (${profile.tagline})')
      ..writeln('Currency   : ${profile.currencyCode}')
      ..writeln('Theme Mode : ${profile.themeMode}')
      ..writeln('Focus Goal : ${profile.dailyFocusGoalMinutes} mins/day')
      ..writeln(
        'Quick Ball : ${profile.showFloatingQuickBall ? "Enabled" : "Hidden"}',
      );

    if (sl.isRegistered<TodayHubBloc>()) {
      final todayState = sl<TodayHubBloc>().state;
      if (todayState is TodayHubLoaded) {
        buffer.writeln(
          'Today Hub  : ${todayState.completedHabits}/${todayState.habits.length} habits, ${todayState.timelineItems.length} timeline tasks',
        );
      }
    }
    if (sl.isRegistered<PlannerBloc>()) {
      final plannerState = sl<PlannerBloc>().state;
      if (plannerState is PlannerLoaded) {
        buffer.writeln(
          'Planner    : ${plannerState.completedCount}/${plannerState.items.length} scheduled items completed',
        );
      }
    }
    if (sl.isRegistered<MoneyBloc>()) {
      final moneyState = sl<MoneyBloc>().state;
      if (moneyState is MoneyLoaded) {
        buffer.writeln(
          'Money      : ${moneyState.allTransactions.length} transactions, '
          '${moneyState.accounts.length} accounts, '
          '${moneyState.subscriptions.length} subscriptions, '
          '${moneyState.ious.length} IOUs',
        );
      }
    }
    if (sl.isRegistered<NotesBloc>()) {
      final notesState = sl<NotesBloc>().state;
      if (notesState is NotesLoaded) {
        buffer.writeln(
          'Notes      : ${notesState.notes.length} notes & checklists',
        );
      }
    }
    buffer.writeln('═══════════════════════════════════════════');
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!context.mounted) return;
    if (profile.enableHapticFeedback) {
      unawaited(HapticFeedback.lightImpact());
    }
    SnackbarUtils.showSuccess(
      context,
      StringConstants.workspaceBackupCopiedMessage,
    );
  }

  Future<void> _exportPortableJsonBackup(
    BuildContext context,
    UserProfileEntity profile,
  ) async {
    if (!sl.isRegistered<WorkspaceBackupService>()) return;
    try {
      final jsonText = await sl<WorkspaceBackupService>().exportWorkspaceJson();
      await Clipboard.setData(ClipboardData(text: jsonText));
      if (!context.mounted) return;
      if (profile.enableHapticFeedback) {
        unawaited(HapticFeedback.lightImpact());
      }
      SnackbarUtils.showSuccess(
        context,
        'Portable JSON backup copied to clipboard',
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'backup.export');
      if (context.mounted) {
        SnackbarUtils.showError(
          context,
          AppMonitor.friendlyMessage(e, fallbackAction: 'export your backup'),
        );
      }
    }
  }

  Future<void> _openRestoreJsonDialog(BuildContext context) async {
    if (!sl.isRegistered<WorkspaceBackupService>()) return;
    final pastedJson = await showDialog<String>(
      context: context,
      builder: (_) => const _RestoreJsonDialog(),
    );
    if (pastedJson == null || pastedJson.trim().isEmpty || !context.mounted) {
      return;
    }
    try {
      final res = await sl<WorkspaceBackupService>().restoreWorkspaceJson(
        pastedJson.trim(),
      );
      if (!context.mounted) return;
      SnackbarUtils.showSuccess(
        context,
        'Restored ${res.habitsRestored} habits, ${res.tasksRestored} tasks, ${res.transactionsRestored} transactions, and ${res.notesRestored} notes.',
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'backup.restore');
      if (context.mounted) {
        SnackbarUtils.showError(
          context,
          AppMonitor.friendlyMessage(e, fallbackAction: 'restore your backup'),
        );
      }
    }
  }

  Future<void> _confirmStartFresh(BuildContext context) async {
    if (!sl.isRegistered<WorkspaceBackupService>()) return;
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Clear sample data?',
      message:
          'This removes demo habits, tasks, notes, and transactions so you can start fresh. Your theme and currency preferences stay intact.',
      confirmLabel: 'Clear and start fresh',
      isDestructive: true,
    );
    if (confirmed == true && context.mounted) {
      await sl<WorkspaceBackupService>().clearSampleDataAndStartFresh();
      if (!context.mounted) return;
      SnackbarUtils.showSuccess(context, 'Workspace cleared. Ready to start.');
    }
  }

  Future<void> _copyDiagnosticsReport(
    BuildContext context,
    UserProfileEntity profile,
  ) async {
    final report = AppMonitor.instance.snapshot().toUserSupportSummary();
    await Clipboard.setData(ClipboardData(text: report));
    if (!context.mounted) return;
    if (profile.enableHapticFeedback) {
      unawaited(HapticFeedback.lightImpact());
    }
    SnackbarUtils.showSuccess(
      context,
      StringConstants.diagnosticsCopiedMessage,
    );
  }

  String _formatCurrencyChipLabel(AppCurrency curr) {
    final sym = curr.symbol.trim();
    if (sym.isEmpty || sym.toUpperCase() == curr.code.toUpperCase()) {
      return curr.code;
    }
    return '$sym ${curr.code}';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return BlocProvider<ProfileBloc>.value(
      value: sl<ProfileBloc>(),
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final profile = state.profile;
          final effectiveDark =
              profile.themeMode == 'dark' ||
              (profile.themeMode == 'system' && palette.isDark);
          final health = AppMonitor.instance.snapshot();
          final darkSubtitle = switch (profile.themeMode) {
            'dark' => StringConstants.darkModeActiveSubtitle,
            'light' => StringConstants.lightModeActiveSubtitle,
            _ =>
              palette.isDark
                  ? StringConstants.systemDarkSubtitle
                  : StringConstants.systemLightSubtitle,
          };

          return Scaffold(
            key: const ValueKey('profile_settings_sheet'),
            backgroundColor: palette.scaffold,
            appBar: AppBar(
              backgroundColor: palette.scaffold,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: IconButton(
                tooltip: 'Close',
                icon: Icon(Icons.arrow_back_rounded, color: palette.heading),
                onPressed: () {
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    GoRouter.maybeOf(context)?.go('/');
                  }
                },
              ),
              title: AppText(
                StringConstants.profileTitle,
                style: text.titleLarge?.copyWith(
                  color: palette.heading,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageGutter,
                  AppSpacing.xs,
                  AppSpacing.pageGutter,
                  AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── 1. Executive Identity Hero Card ─────────────────
                        AppPremiumHeroCard.indigo(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(2.5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(21),
                                  border: Border.all(
                                    color: AppColors.textWhite.withValues(
                                      alpha: 0.28,
                                    ),
                                    width: 1.5,
                                  ),
                                ),
                                child: UserAvatarWidget(
                                  profile: profile,
                                  size: 56,
                                  borderRadius: 18,
                                  showEditBadge: true,
                                  onTap: () => context.read<ProfileBloc>().add(
                                    const PickAvatarPhoto(fromCamera: false),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppText(
                                      profile.displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.titleLarge?.copyWith(
                                        color: AppColors.textWhite,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.35,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    AppText(
                                      profile.tagline,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.bodySmall?.copyWith(
                                        color: AppColors.textWhite.withValues(
                                          alpha: 0.74,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              _GlassAvatarAction(
                                tooltip: 'Gallery photo',
                                icon: Icons.photo_library_outlined,
                                onPressed: () =>
                                    context.read<ProfileBloc>().add(
                                      const PickAvatarPhoto(fromCamera: false),
                                    ),
                              ),
                              const SizedBox(width: 6),
                              _GlassAvatarAction(
                                tooltip: 'Camera photo',
                                icon: Icons.photo_camera_outlined,
                                onPressed: () =>
                                    context.read<ProfileBloc>().add(
                                      const PickAvatarPhoto(fromCamera: true),
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 2. Optional Local-Server Account & Sync Card ────
                        // Promoted right to the top so account/backup is never buried.
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: AppText(
                            'Account & backup',
                            style: text.labelMedium?.copyWith(
                              color: palette.caption,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const AccountEntryCard(),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 3. Appearance & Dark Mode ───────────────────────
                        _SettingsGroupCard(
                          title: StringConstants.appearanceAndDarkModeSection,
                          icon: effectiveDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          accentColor: AppColors.primary,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_dark_mode_switch',
                                ),
                                title: StringConstants.darkModeToggleTitle,
                                subtitle: darkSubtitle,
                                value: effectiveDark,
                                activeColor: AppColors.primary,
                                onChanged: (enableDark) {
                                  if (profile.enableHapticFeedback) {
                                    unawaited(HapticFeedback.selectionClick());
                                  }
                                  context.read<ProfileBloc>().add(
                                    ChangeThemeModePreference(
                                      enableDark ? 'dark' : 'light',
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: palette.divider,
                              ),
                              const SizedBox(height: 12),
                              AppSegmentedControl<String>(
                                selected: profile.themeMode,
                                accentColor: AppColors.primary,
                                onChanged: (mode) => context
                                    .read<ProfileBloc>()
                                    .add(ChangeThemeModePreference(mode)),
                                options: const [
                                  AppSegmentOption(
                                    segmentKey: ValueKey('theme_mode_system'),
                                    value: 'system',
                                    label: StringConstants.themeSystem,
                                    icon: Icons.brightness_auto_rounded,
                                  ),
                                  AppSegmentOption(
                                    segmentKey: ValueKey('theme_mode_light'),
                                    value: 'light',
                                    label: StringConstants.themeLight,
                                    icon: Icons.light_mode_rounded,
                                  ),
                                  AppSegmentOption(
                                    segmentKey: ValueKey('theme_mode_dark'),
                                    value: 'dark',
                                    label: StringConstants.themeDark,
                                    icon: Icons.dark_mode_rounded,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 4. Identity & Avatar Presets (Unclipped 2x3) ────
                        _SettingsGroupCard(
                          title: 'Profile details',
                          icon: Icons.badge_outlined,
                          accentColor: AppColors.primary,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (profile.hasCustomPhoto) ...[
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () => context
                                        .read<ProfileBloc>()
                                        .add(const ClearCustomAvatarPhoto()),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                    ),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                      padding: EdgeInsets.zero,
                                    ),
                                    label: const AppText('Remove photo'),
                                  ),
                                ),
                                const SizedBox(height: 6),
                              ],
                              AppText(
                                'Avatar style',
                                style: text.labelMedium?.copyWith(
                                  color: palette.heading,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (
                                var row = 0;
                                row < UserAvatarWidget.presets.length;
                                row += 2
                              ) ...[
                                if (row > 0) const SizedBox(height: 8),
                                Row(
                                  children: [
                                    for (var col = 0; col < 2; col++) ...[
                                      if (col > 0) const SizedBox(width: 8),
                                      Expanded(
                                        child:
                                            row + col <
                                                UserAvatarWidget.presets.length
                                            ? _AvatarPresetTile(
                                                tileKey: ValueKey(
                                                  'avatar_preset_chip_${row + col}',
                                                ),
                                                preset: UserAvatarWidget
                                                    .presets[row + col],
                                                selected:
                                                    !profile.hasCustomPhoto &&
                                                    profile.avatarPresetIndex ==
                                                        row + col,
                                                onTap: () {
                                                  if (profile
                                                      .enableHapticFeedback) {
                                                    unawaited(
                                                      HapticFeedback.selectionClick(),
                                                    );
                                                  }
                                                  context
                                                      .read<ProfileBloc>()
                                                      .add(
                                                        SelectAvatarPreset(
                                                          row + col,
                                                        ),
                                                      );
                                                },
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              TextField(
                                key: const ValueKey('profile_name_input'),
                                controller: _nameController,
                                textCapitalization: TextCapitalization.words,
                                style: text.bodyMedium?.copyWith(
                                  color: palette.heading,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Display name',
                                  filled: true,
                                  fillColor: palette.scaffold,
                                  prefixIcon: const Icon(
                                    Icons.person_outline_rounded,
                                    size: 19,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextField(
                                key: const ValueKey('profile_tagline_input'),
                                controller: _taglineController,
                                style: text.bodyMedium?.copyWith(
                                  color: palette.heading,
                                ),
                                decoration: InputDecoration(
                                  labelText: 'Tagline or role',
                                  filled: true,
                                  fillColor: palette.scaffold,
                                  prefixIcon: const Icon(
                                    Icons.work_outline_rounded,
                                    size: 19,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                key: const ValueKey(
                                  'save_profile_identity_btn',
                                ),
                                onPressed: () =>
                                    _saveIdentity(context, profile),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.textWhite,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: AppRadius.radiusMd,
                                  ),
                                ),
                                child: const AppText('Save profile'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 5. Regional, Focus & Feedback (3x2 Currencies) ──
                        _SettingsGroupCard(
                          title: 'Preferences',
                          icon: Icons.tune_rounded,
                          accentColor: AppColors.moduleTime,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppText(
                                StringConstants.activeCurrencyTitle,
                                style: text.labelMedium?.copyWith(
                                  color: palette.heading,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (
                                var row = 0;
                                row < CurrencyUtils.supportedCurrencies.length;
                                row += 3
                              ) ...[
                                if (row > 0) const SizedBox(height: 8),
                                Row(
                                  children: [
                                    for (var col = 0; col < 3; col++) ...[
                                      if (col > 0) const SizedBox(width: 8),
                                      Expanded(
                                        child:
                                            row + col <
                                                CurrencyUtils
                                                    .supportedCurrencies
                                                    .length
                                            ? _CurrencyGridTile(
                                                tileKey: ValueKey(
                                                  'currency_chip_${CurrencyUtils.supportedCurrencies[row + col].code}',
                                                ),
                                                label: _formatCurrencyChipLabel(
                                                  CurrencyUtils
                                                      .supportedCurrencies[row +
                                                      col],
                                                ),
                                                selected:
                                                    profile.currencyCode ==
                                                    CurrencyUtils
                                                        .supportedCurrencies[row +
                                                            col]
                                                        .code,
                                                onTap: () => context
                                                    .read<ProfileBloc>()
                                                    .add(
                                                      ChangeCurrencyPreference(
                                                        CurrencyUtils
                                                            .supportedCurrencies[row +
                                                                col]
                                                            .code,
                                                      ),
                                                    ),
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              AppText(
                                StringConstants.dailyFocusGoalTitle,
                                style: text.labelMedium?.copyWith(
                                  color: palette.heading,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  for (var i = 0; i < 4; i++) ...[
                                    if (i > 0) const SizedBox(width: 8),
                                    Expanded(
                                      child: _GoalSegmentTile(
                                        minutes: const [50, 100, 150, 200][i],
                                        selected:
                                            profile.dailyFocusGoalMinutes ==
                                            const [50, 100, 150, 200][i],
                                        onTap: () =>
                                            context.read<ProfileBloc>().add(
                                              ChangeDailyFocusGoal(
                                                const [50, 100, 150, 200][i],
                                              ),
                                            ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              Divider(height: 24, color: palette.divider),
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_auto_play_briefing',
                                ),
                                title: StringConstants.autoPlayBriefingTitle,
                                subtitle:
                                    StringConstants.autoPlayBriefingSubtitle,
                                value: profile.autoPlayAudioBriefing,
                                activeColor: AppColors.primary,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleAutoPlayBriefing(val)),
                              ),
                              Divider(height: 20, color: palette.divider),
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_haptic_feedback',
                                ),
                                title: StringConstants.hapticFeedbackTitle,
                                subtitle:
                                    StringConstants.hapticFeedbackSubtitle,
                                value: profile.enableHapticFeedback,
                                activeColor: AppColors.secondary,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleHapticFeedback(val)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 6. Workspace & Today Cards ──────────────────────
                        _SettingsGroupCard(
                          title: 'Workspace layout',
                          icon: Icons.dashboard_customize_outlined,
                          accentColor: AppColors.moduleNotes,
                          child: Column(
                            children: [
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_quick_access_ball',
                                ),
                                title: StringConstants.quickAccessBallTitle,
                                subtitle:
                                    StringConstants.quickAccessBallSubtitle,
                                value: profile.showFloatingQuickBall,
                                activeColor: AppColors.primary,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleFloatingQuickBall(val)),
                              ),
                              Divider(height: 20, color: palette.divider),
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_quick_launch_dock',
                                ),
                                title:
                                    StringConstants.quickLaunchDockToggleTitle,
                                subtitle: StringConstants
                                    .quickLaunchDockToggleSubtitle,
                                value: profile.showQuickLaunchDock,
                                activeColor: AppColors.moduleNotes,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleQuickLaunchDock(val)),
                              ),
                              Divider(height: 20, color: palette.divider),
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_audio_brief_card',
                                ),
                                title:
                                    StringConstants.audioBriefBannerToggleTitle,
                                subtitle: StringConstants
                                    .audioBriefBannerToggleSubtitle,
                                value: profile.showAudioBriefCard,
                                activeColor: AppColors.primary,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleAudioBriefCard(val)),
                              ),
                              Divider(height: 20, color: palette.divider),
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_safe_spend_card',
                                ),
                                title:
                                    StringConstants.safeSpendBannerToggleTitle,
                                subtitle: StringConstants
                                    .safeSpendBannerToggleSubtitle,
                                value: profile.showSafeSpendCard,
                                activeColor: AppColors.moduleMoney,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleSafeSpendCard(val)),
                              ),
                              Divider(height: 20, color: palette.divider),
                              _SwitchRow(
                                switchKey: const ValueKey(
                                  'toggle_evening_wrap_up_card',
                                ),
                                title: StringConstants.eveningWrapUpToggleTitle,
                                subtitle:
                                    StringConstants.eveningWrapUpToggleSubtitle,
                                value: profile.showEveningWrapUpCard,
                                activeColor: AppColors.focusPomodoro,
                                onChanged: (val) => context
                                    .read<ProfileBloc>()
                                    .add(ToggleEveningWrapUpCard(val)),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 7. Local Backups & Data Management ──────────────
                        _SettingsGroupCard(
                          title: 'Local backups',
                          icon: Icons.folder_copy_outlined,
                          accentColor: AppColors.moduleMoney,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      key: const ValueKey(
                                        'export_json_backup_btn',
                                      ),
                                      onPressed: () =>
                                          _exportPortableJsonBackup(
                                            context,
                                            profile,
                                          ),
                                      icon: const Icon(
                                        Icons.download_outlined,
                                        size: 17,
                                      ),
                                      label: const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: AppText('Export JSON'),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: palette.heading,
                                        side: BorderSide(color: palette.border),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: AppRadius.radiusMd,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      key: const ValueKey(
                                        'restore_json_backup_btn',
                                      ),
                                      onPressed: () =>
                                          _openRestoreJsonDialog(context),
                                      icon: const Icon(
                                        Icons.upload_outlined,
                                        size: 17,
                                      ),
                                      label: const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: AppText('Restore JSON'),
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: palette.heading,
                                        side: BorderSide(color: palette.border),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                        shape: const RoundedRectangleBorder(
                                          borderRadius: AppRadius.radiusMd,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                key: const ValueKey(
                                  'copy_workspace_backup_btn',
                                ),
                                onPressed: () => _copyWorkspaceBackupSummary(
                                  context,
                                  profile,
                                ),
                                icon: const Icon(Icons.copy_rounded, size: 17),
                                label: const AppText('Copy backup summary'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.heading,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: AppRadius.radiusMd,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextButton.icon(
                                key: const ValueKey('clear_sample_data_btn'),
                                onPressed: () => _confirmStartFresh(context),
                                icon: const Icon(
                                  Icons.cleaning_services_outlined,
                                  size: 16,
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.warning,
                                ),
                                label: const AppText(
                                  'Clear sample data and start fresh',
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 8. App Care & Support Summary ───────────────────
                        _SettingsGroupCard(
                          title: StringConstants.systemHealthSectionTitle,
                          icon: Icons.health_and_safety_outlined,
                          accentColor: AppColors.success,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color:
                                          health.status ==
                                              AppHealthStatus.healthy
                                          ? AppColors.success
                                          : AppColors.warning,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: AppText(
                                      health.userStatusLabel,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.titleSmall?.copyWith(
                                        color: palette.heading,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: AppText(
                                        health.securityAlerts == 0
                                            ? 'Vault protected'
                                            : 'Alert',
                                        maxLines: 1,
                                        style: text.caption.copyWith(
                                          color: AppColors.moduleVault,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              AppText(
                                health.userReassuranceMessage,
                                style: text.bodySmall?.copyWith(
                                  color: palette.caption,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                key: const ValueKey(
                                  'copy_diagnostics_report_btn',
                                ),
                                onPressed: () =>
                                    _copyDiagnosticsReport(context, profile),
                                icon: const Icon(
                                  Icons.support_agent_rounded,
                                  size: 17,
                                ),
                                label: const AppText(
                                  StringConstants.copyDiagnosticsLabel,
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.heading,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: AppRadius.radiusMd,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 8b. Smart Automations & Optional AI Key ─────────
                        Padding(
                          padding: const EdgeInsets.only(left: 4, bottom: 8),
                          child: AppText(
                            'Smart Automations & AI',
                            style: text.labelMedium?.copyWith(
                              color: palette.caption,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const AutomationsCard(),
                        const SizedBox(height: AppSpacing.lg),

                        // ── 9. Footer Actions & Version ─────────────────────
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          children: [
                            TextButton.icon(
                              key: const ValueKey('replay_onboarding_btn'),
                              onPressed: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                                GoRouter.maybeOf(
                                  context,
                                )?.push('/onboarding?replay=1');
                              },
                              icon: const Icon(
                                Icons.waving_hand_outlined,
                                size: 16,
                              ),
                              label: const AppText('Welcome setup'),
                            ),
                            TextButton.icon(
                              key: const ValueKey(
                                'reset_profile_preferences_btn',
                              ),
                              onPressed: () => context.read<ProfileBloc>().add(
                                const ResetProfilePreferences(),
                              ),
                              icon: const Icon(Icons.restore_rounded, size: 16),
                              label: const AppText('Reset defaults'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Center(
                          child: AppText(
                            'Daily Life OS v2.0.0',
                            style: text.caption.copyWith(
                              color: palette.caption,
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
        },
      ),
    );
  }
}

class _SettingsGroupCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final Widget child;

  const _SettingsGroupCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: AppText(
            title,
            style: text.labelMedium?.copyWith(
              color: palette.caption,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: AppRadius.radiusLg,
            border: Border.all(color: palette.divider),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final Key switchKey;
  final String title;
  final String subtitle;
  final bool value;
  final Color activeColor;
  final ValueChanged<bool> onChanged;

  const _SwitchRow({
    required this.switchKey,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                title,
                style: text.bodyMedium?.copyWith(
                  color: palette.heading,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              AppText(
                subtitle,
                style: text.caption.copyWith(
                  color: palette.caption,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch.adaptive(
          key: switchKey,
          value: value,
          activeTrackColor: activeColor,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _AvatarPresetTile extends StatelessWidget {
  final Key tileKey;
  final AvatarPresetStyle preset;
  final bool selected;
  final VoidCallback onTap;

  const _AvatarPresetTile({
    required this.tileKey,
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final swatch = preset.gradientColors.first;

    return Material(
      color: selected
          ? swatch.withValues(alpha: palette.isDark ? 0.22 : 0.11)
          : palette.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusSm,
        side: BorderSide(
          color: selected ? swatch : AppColors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: tileKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(colors: preset.gradientColors),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  preset.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
                    color: selected ? palette.heading : palette.body,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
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

class _CurrencyGridTile extends StatelessWidget {
  final Key tileKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CurrencyGridTile({
    required this.tileKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: palette.isDark ? 0.22 : 0.11)
          : palette.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusSm,
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: tileKey,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AppText(
                label,
                maxLines: 1,
                style: text.labelMedium?.copyWith(
                  color: selected ? AppColors.primary : palette.heading,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalSegmentTile extends StatelessWidget {
  final int minutes;
  final bool selected;
  final VoidCallback onTap;

  const _GoalSegmentTile({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Material(
      color: selected
          ? AppColors.focusPomodoro.withValues(
              alpha: palette.isDark ? 0.22 : 0.12,
            )
          : palette.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusSm,
        side: BorderSide(
          color: selected ? AppColors.focusPomodoro : AppColors.transparent,
          width: 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AppText(
                '${minutes}m',
                maxLines: 1,
                style: text.labelMedium?.copyWith(
                  color: selected ? AppColors.focusPomodoro : palette.heading,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RestoreJsonDialog extends StatefulWidget {
  const _RestoreJsonDialog();

  @override
  State<_RestoreJsonDialog> createState() => _RestoreJsonDialogState();
}

class _RestoreJsonDialogState extends State<_RestoreJsonDialog> {
  final TextEditingController _jsonCtrl = TextEditingController();

  @override
  void dispose() {
    _jsonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return AlertDialog(
      backgroundColor: palette.card,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      title: AppText.titleMedium(
        'Restore JSON snapshot',
        color: palette.heading,
      ),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppText.bodySmall(
              'Paste a Daily Life OS JSON backup below to restore your habits, reminders, transactions, and notes.',
              color: palette.caption,
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  final clip = await Clipboard.getData('text/plain');
                  if (clip?.text != null && mounted) {
                    _jsonCtrl.text = clip!.text!;
                  }
                },
                icon: const Icon(Icons.content_paste_rounded, size: 16),
                label: const AppText('Paste from clipboard'),
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              key: const ValueKey('restore_backup_json_input'),
              controller: _jsonCtrl,
              maxLines: 5,
              style: text.bodySmall?.copyWith(color: palette.heading),
              decoration: InputDecoration(
                hintText: '{"format": "daily_life_os_backup", ...}',
                filled: true,
                fillColor: palette.surfaceMuted,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.radiusSm,
                  borderSide: BorderSide(color: palette.border),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText(StringConstants.cancel),
        ),
        FilledButton(
          key: const ValueKey('confirm_restore_json_btn'),
          onPressed: () => Navigator.of(context).pop(_jsonCtrl.text),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.moduleMoney,
            foregroundColor: AppColors.textWhite,
          ),
          child: const AppText('Restore now'),
        ),
      ],
    );
  }
}

class _GlassAvatarAction extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  const _GlassAvatarAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppColors.textWhite.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(11),
          side: BorderSide(color: AppColors.textWhite.withValues(alpha: 0.22)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(11),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icon, size: 18, color: AppColors.textWhite),
          ),
        ),
      ),
    );
  }
}
