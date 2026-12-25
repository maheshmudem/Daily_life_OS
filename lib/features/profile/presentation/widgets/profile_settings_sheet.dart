import 'dart:async';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/backup/workspace_backup_service.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/monitoring/app_monitor.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../di/injection_container.dart';
import '../../../money/presentation/bloc/money_bloc.dart';
import '../../../notes/presentation/bloc/notes_bloc.dart';
import '../../../planner/presentation/bloc/planner_bloc.dart';
import '../../../today_hub/presentation/bloc/today_hub_bloc.dart';
import '../../domain/entities/user_profile_entity.dart';
import '../bloc/profile_bloc.dart';
import 'user_avatar_widget.dart';

class ProfileSettingsSheet extends StatefulWidget {
  const ProfileSettingsSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => BlocProvider<ProfileBloc>.value(
        value: sl<ProfileBloc>(),
        child: const ProfileSettingsSheet(),
      ),
    );
  }

  @override
  State<ProfileSettingsSheet> createState() => _ProfileSettingsSheetState();
}

class _ProfileSettingsSheetState extends State<ProfileSettingsSheet> {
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
    context.read<ProfileBloc>().add(
      UpdateProfileIdentity(
        displayName: _nameController.text,
        tagline: _taglineController.text,
      ),
    );
    FocusScope.of(context).unfocus();
    SnackbarUtils.showSuccess(
      context,
      '${StringConstants.profileSavedMessage}: ${_nameController.text.trim().isEmpty ? 'Aarav' : _nameController.text.trim()}',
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
        buffer
          ..writeln('───────────────────────────────────────────')
          ..writeln(
            'Today Hub  : ${todayState.completedHabits}/${todayState.habits.length} habits • ${todayState.timelineItems.length} timeline tasks',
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
          'Money      : ${moneyState.allTransactions.length} transactions • '
          '${moneyState.accounts.length} accounts • '
          '${moneyState.subscriptions.length} subscriptions • '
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
    final jsonCtrl = TextEditingController();
    final pastedJson = await showDialog<String>(
      context: context,
      builder: (dialogCtx) {
        final palette = dialogCtx.palette;
        final text = dialogCtx.text;
        return AlertDialog(
          backgroundColor: palette.card,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
          title: AppText.titleMedium(
            'Restore JSON Snapshot',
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
                      if (clip?.text != null) {
                        jsonCtrl.text = clip!.text!;
                      }
                    },
                    icon: const Icon(Icons.content_paste_rounded, size: 16),
                    label: const AppText('Paste from clipboard'),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  key: const ValueKey('restore_backup_json_input'),
                  controller: jsonCtrl,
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
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const AppText(StringConstants.cancel),
            ),
            FilledButton(
              key: const ValueKey('confirm_restore_json_btn'),
              onPressed: () => Navigator.of(dialogCtx).pop(jsonCtrl.text),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.moduleMoney,
                foregroundColor: AppColors.textWhite,
              ),
              child: const AppText('Restore now'),
            ),
          ],
        );
      },
    );
    jsonCtrl.dispose();
    if (pastedJson == null || !context.mounted) return;

    try {
      final res = await sl<WorkspaceBackupService>().restoreWorkspaceJson(
        pastedJson,
      );
      if (!context.mounted) return;
      SnackbarUtils.showSuccess(
        context,
        'Restored ${res.totalPrimaryItems} workspace items',
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'backup.restore');
      if (context.mounted) {
        SnackbarUtils.showError(
          context,
          AppMonitor.friendlyMessage(e, fallbackAction: 'restore that backup'),
        );
      }
    }
  }

  Future<void> _confirmStartFresh(BuildContext context) async {
    if (!sl.isRegistered<WorkspaceBackupService>()) return;
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Clear Sample Data & Start Fresh?',
      message:
          'This removes current habits, tasks, transactions, and notes so you can begin with a clean workspace. Your theme and currency settings stay intact.',
      confirmLabel: 'Start Fresh',
      isDestructive: true,
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await sl<WorkspaceBackupService>().clearSampleDataAndStartFresh();
      if (!context.mounted) return;
      SnackbarUtils.showSuccess(
        context,
        'Workspace cleared — ready for a fresh start',
      );
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'backup.startFresh');
      if (context.mounted) {
        SnackbarUtils.showError(
          context,
          AppMonitor.friendlyMessage(e, fallbackAction: 'clear your workspace'),
        );
      }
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

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final media = MediaQuery.of(context);

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        final isDarkActive =
            profile.themeMode == 'dark' ||
            (profile.themeMode == 'system' && palette.isDark);
        final darkModeSubtitle = switch (profile.themeMode) {
          'dark' => StringConstants.darkModeActiveSubtitle,
          'light' => StringConstants.lightModeActiveSubtitle,
          _ =>
            palette.isDark
                ? StringConstants.systemDarkSubtitle
                : StringConstants.systemLightSubtitle,
        };
        final health = AppMonitor.instance.snapshot();

        return Container(
          key: const ValueKey('profile_settings_sheet'),
          constraints: BoxConstraints(maxHeight: media.size.height * 0.90),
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
              // Drag handle
              const Center(child: AppSheetHandle()),
              AppSpacing.gapH12,

              // Sheet Header
              Row(
                children: [
                  UserAvatarWidget(
                    profile: profile,
                    size: 44,
                    borderRadius: 13,
                  ),
                  AppSpacing.gapW12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.titleLarge(
                          StringConstants.profileTitle,
                          color: palette.heading,
                        ),
                        const SizedBox(height: 2),
                        AppText.caption(
                          StringConstants.profileSubtitle,
                          color: palette.caption,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 22,
                      color: palette.caption,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              AppSpacing.gapH16,

              // Scrollable Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 0. Appearance & Dark Mode Quick Control Card
                      _SectionCard(
                        title: StringConstants.appearanceAndDarkModeSection,
                        icon: isDarkActive
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        accentColor: isDarkActive
                            ? AppColors.primaryLight
                            : AppColors.primary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_dark_mode_switch',
                              ),
                              icon: isDarkActive
                                  ? Icons.dark_mode_rounded
                                  : Icons.wb_sunny_rounded,
                              iconColor: isDarkActive
                                  ? AppColors.primaryLight
                                  : AppColors.warning,
                              title: StringConstants.darkModeToggleTitle,
                              subtitle: darkModeSubtitle,
                              value: isDarkActive,
                              onChanged: (enabled) {
                                if (profile.enableHapticFeedback) {
                                  unawaited(HapticFeedback.selectionClick());
                                }
                                context.read<ProfileBloc>().add(
                                  ToggleDarkModePreference(enabled),
                                );
                              },
                            ),
                            Divider(height: 18, color: palette.border),
                            AppText(
                              StringConstants.appearanceModeTitle,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.heading,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _ThemeModeOption(
                                  optionKey: const ValueKey(
                                    'theme_mode_system',
                                  ),
                                  label: StringConstants.themeSystem,
                                  icon: Icons.brightness_auto_rounded,
                                  selected: profile.themeMode == 'system',
                                  onTap: () {
                                    if (profile.enableHapticFeedback) {
                                      unawaited(
                                        HapticFeedback.selectionClick(),
                                      );
                                    }
                                    context.read<ProfileBloc>().add(
                                      const ChangeThemeModePreference('system'),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                _ThemeModeOption(
                                  optionKey: const ValueKey('theme_mode_light'),
                                  label: StringConstants.themeLight,
                                  icon: Icons.light_mode_rounded,
                                  selected: profile.themeMode == 'light',
                                  onTap: () {
                                    if (profile.enableHapticFeedback) {
                                      unawaited(
                                        HapticFeedback.selectionClick(),
                                      );
                                    }
                                    context.read<ProfileBloc>().add(
                                      const ChangeThemeModePreference('light'),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                _ThemeModeOption(
                                  optionKey: const ValueKey('theme_mode_dark'),
                                  label: StringConstants.themeDark,
                                  icon: Icons.dark_mode_rounded,
                                  selected: profile.themeMode == 'dark',
                                  onTap: () {
                                    if (profile.enableHapticFeedback) {
                                      unawaited(
                                        HapticFeedback.selectionClick(),
                                      );
                                    }
                                    context.read<ProfileBloc>().add(
                                      const ChangeThemeModePreference('dark'),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // 1. Identity & Profile Picture Card
                      _SectionCard(
                        title: StringConstants.avatarSectionTitle,
                        icon: Icons.badge_rounded,
                        accentColor: AppColors.primary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Photo Picker & Avatar Preset Selector
                            Row(
                              children: [
                                UserAvatarWidget(
                                  profile: profile,
                                  size: 58,
                                  borderRadius: 16,
                                  showEditBadge: true,
                                  onTap: () => context.read<ProfileBloc>().add(
                                    const PickAvatarPhoto(fromCamera: false),
                                  ),
                                ),
                                AppSpacing.gapW12,
                                Expanded(
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _ActionChipButton(
                                        icon: Icons.photo_library_rounded,
                                        label: StringConstants.pickFromGallery,
                                        color: AppColors.primary,
                                        onTap: () =>
                                            context.read<ProfileBloc>().add(
                                              const PickAvatarPhoto(
                                                fromCamera: false,
                                              ),
                                            ),
                                      ),
                                      _ActionChipButton(
                                        icon: Icons.photo_camera_rounded,
                                        label: StringConstants.takeCameraPhoto,
                                        color: AppColors.secondary,
                                        onTap: () =>
                                            context.read<ProfileBloc>().add(
                                              const PickAvatarPhoto(
                                                fromCamera: true,
                                              ),
                                            ),
                                      ),
                                      if (profile.hasCustomPhoto)
                                        _ActionChipButton(
                                          icon: Icons.palette_rounded,
                                          label: StringConstants.removePhoto,
                                          color: AppColors.warning,
                                          onTap: () =>
                                              context.read<ProfileBloc>().add(
                                                const ClearCustomAvatarPhoto(),
                                              ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            AppSpacing.gapH12,

                            // 6 Curated Avatar Gradient Presets
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: List.generate(
                                  UserAvatarWidget.presets.length,
                                  (index) {
                                    final preset =
                                        UserAvatarWidget.presets[index];
                                    final isSelected =
                                        !profile.hasCustomPhoto &&
                                        profile.avatarPresetIndex == index;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: GestureDetector(
                                        key: ValueKey(
                                          'avatar_preset_chip_$index',
                                        ),
                                        onTap: () {
                                          if (profile.enableHapticFeedback) {
                                            unawaited(
                                              HapticFeedback.selectionClick(),
                                            );
                                          }
                                          context.read<ProfileBloc>().add(
                                            SelectAvatarPreset(index),
                                          );
                                        },
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 180,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? preset.gradientColors.first
                                                      .withValues(
                                                        alpha: palette.isDark
                                                            ? 0.24
                                                            : 0.12,
                                                      )
                                                : palette.card,
                                            borderRadius: AppRadius.radiusFull,
                                            border: Border.all(
                                              color: isSelected
                                                  ? preset.gradientColors.first
                                                  : palette.border,
                                              width: isSelected ? 1.5 : 1.0,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 14,
                                                height: 14,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors:
                                                        preset.gradientColors,
                                                  ),
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              AppText(
                                                preset.label,
                                                style: text.labelSmall
                                                    ?.copyWith(
                                                      fontSize: 11,
                                                      fontWeight: isSelected
                                                          ? FontWeight.w700
                                                          : FontWeight.w500,
                                                      color: isSelected
                                                          ? preset
                                                                .gradientColors
                                                                .first
                                                          : palette.body,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                            AppSpacing.gapH16,

                            // Display Name Input
                            AppText(
                              StringConstants.displayNameLabel,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.heading,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              key: const ValueKey('profile_name_input'),
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              style: text.bodyMedium?.copyWith(
                                color: palette.heading,
                                fontWeight: FontWeight.w600,
                              ),
                              decoration: InputDecoration(
                                hintText: StringConstants.displayNameHint,
                                prefixIcon: const Icon(
                                  Icons.person_outline_rounded,
                                  size: 18,
                                ),
                                isDense: true,
                                filled: true,
                                fillColor: palette.card,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 11,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: AppRadius.radiusSm,
                                  borderSide: BorderSide(color: palette.border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: AppRadius.radiusSm,
                                  borderSide: BorderSide(color: palette.border),
                                ),
                              ),
                            ),
                            AppSpacing.gapH12,

                            // Tagline Input
                            AppText(
                              StringConstants.taglineLabel,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.heading,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              key: const ValueKey('profile_tagline_input'),
                              controller: _taglineController,
                              style: text.bodyMedium?.copyWith(
                                color: palette.heading,
                              ),
                              decoration: InputDecoration(
                                hintText: StringConstants.taglineHint,
                                prefixIcon: const Icon(
                                  Icons.workspace_premium_outlined,
                                  size: 18,
                                ),
                                isDense: true,
                                filled: true,
                                fillColor: palette.card,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 11,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: AppRadius.radiusSm,
                                  borderSide: BorderSide(color: palette.border),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: AppRadius.radiusSm,
                                  borderSide: BorderSide(color: palette.border),
                                ),
                              ),
                            ),
                            AppSpacing.gapH12,

                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                key: const ValueKey(
                                  'save_profile_identity_btn',
                                ),
                                onPressed: () =>
                                    _saveIdentity(context, profile),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.textWhite,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 11,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: AppRadius.radiusSm,
                                  ),
                                ),
                                icon: const Icon(Icons.check_rounded, size: 18),
                                label: const AppText(StringConstants.save),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // 2. Workspace & Quick-Access Controls Section
                      _SectionCard(
                        title: StringConstants.workspaceControlsSection,
                        icon: Icons.tune_rounded,
                        accentColor: AppColors.secondary,
                        child: Column(
                          children: [
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_quick_access_ball',
                              ),
                              icon: Icons.radio_button_checked_rounded,
                              iconColor: AppColors.primary,
                              title: StringConstants.quickAccessBallTitle,
                              subtitle: StringConstants.quickAccessBallSubtitle,
                              value: profile.showFloatingQuickBall,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleFloatingQuickBall(val)),
                            ),
                            Divider(height: 16, color: palette.border),
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_quick_launch_dock',
                              ),
                              icon: Icons.rocket_launch_rounded,
                              iconColor: AppColors.moduleTime,
                              title: StringConstants.quickLaunchDockToggleTitle,
                              subtitle:
                                  StringConstants.quickLaunchDockToggleSubtitle,
                              value: profile.showQuickLaunchDock,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleQuickLaunchDock(val)),
                            ),
                            Divider(height: 16, color: palette.border),
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_audio_brief_card',
                              ),
                              icon: Icons.graphic_eq_rounded,
                              iconColor: AppColors.primaryLight,
                              title:
                                  StringConstants.audioBriefBannerToggleTitle,
                              subtitle: StringConstants
                                  .audioBriefBannerToggleSubtitle,
                              value: profile.showAudioBriefCard,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleAudioBriefCard(val)),
                            ),
                            Divider(height: 16, color: palette.border),
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_safe_spend_card',
                              ),
                              icon: Icons.account_balance_wallet_rounded,
                              iconColor: AppColors.moduleMoney,
                              title: StringConstants.safeSpendBannerToggleTitle,
                              subtitle:
                                  StringConstants.safeSpendBannerToggleSubtitle,
                              value: profile.showSafeSpendCard,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleSafeSpendCard(val)),
                            ),
                            Divider(height: 16, color: palette.border),
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_evening_wrap_up_card',
                              ),
                              icon: Icons.nights_stay_rounded,
                              iconColor: AppColors.focusPomodoro,
                              title: StringConstants.eveningWrapUpToggleTitle,
                              subtitle:
                                  StringConstants.eveningWrapUpToggleSubtitle,
                              value: profile.showEveningWrapUpCard,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleEveningWrapUpCard(val)),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // 3. Voice, Appearance & Regional Settings Section
                      _SectionCard(
                        title: StringConstants.voiceAndSystemSection,
                        icon: Icons.settings_suggest_rounded,
                        accentColor: AppColors.moduleTime,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Primary Currency Selector
                            AppText(
                              StringConstants.activeCurrencyTitle,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.heading,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: CurrencyUtils.supportedCurrencies.map((
                                curr,
                              ) {
                                final active =
                                    profile.currencyCode == curr.code;
                                return GestureDetector(
                                  key: ValueKey('currency_chip_${curr.code}'),
                                  onTap: () => context.read<ProfileBloc>().add(
                                    ChangeCurrencyPreference(curr.code),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: active
                                          ? AppColors.primary
                                          : palette.card,
                                      borderRadius: AppRadius.radiusFull,
                                      border: Border.all(
                                        color: active
                                            ? AppColors.primary
                                            : palette.border,
                                      ),
                                    ),
                                    child: AppText(
                                      '${curr.symbol.trim()} ${curr.code}',
                                      style: text.labelSmall?.copyWith(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: active
                                            ? AppColors.textWhite
                                            : palette.heading,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            AppSpacing.gapH16,

                            // Daily Deep-Work Focus Target
                            AppText(
                              StringConstants.dailyFocusGoalTitle,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: palette.heading,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [50, 100, 150, 200].map((mins) {
                                final active =
                                    profile.dailyFocusGoalMinutes == mins;
                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: GestureDetector(
                                      onTap: () => context
                                          .read<ProfileBloc>()
                                          .add(ChangeDailyFocusGoal(mins)),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 7,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.focusPomodoro
                                              : palette.card,
                                          borderRadius: AppRadius.radiusSm,
                                          border: Border.all(
                                            color: active
                                                ? AppColors.focusPomodoro
                                                : palette.border,
                                          ),
                                        ),
                                        child: AppText(
                                          '${mins}m',
                                          style: text.labelSmall?.copyWith(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: active
                                                ? AppColors.textWhite
                                                : palette.heading,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            Divider(height: 22, color: palette.border),

                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_auto_play_briefing',
                              ),
                              icon: Icons.record_voice_over_rounded,
                              iconColor: AppColors.primary,
                              title: StringConstants.autoPlayBriefingTitle,
                              subtitle:
                                  StringConstants.autoPlayBriefingSubtitle,
                              value: profile.autoPlayAudioBriefing,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleAutoPlayBriefing(val)),
                            ),
                            Divider(height: 16, color: palette.border),
                            _PreferenceToggleTile(
                              switchKey: const ValueKey(
                                'toggle_haptic_feedback',
                              ),
                              icon: Icons.vibration_rounded,
                              iconColor: AppColors.secondary,
                              title: StringConstants.hapticFeedbackTitle,
                              subtitle: StringConstants.hapticFeedbackSubtitle,
                              value: profile.enableHapticFeedback,
                              onChanged: (val) => context
                                  .read<ProfileBloc>()
                                  .add(ToggleHapticFeedback(val)),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // ── 4. Workspace Data & Portable JSON Backup ─────────
                      _SectionCard(
                        title: StringConstants.workspaceBackupSectionTitle,
                        icon: Icons.cloud_done_outlined,
                        accentColor: AppColors.moduleMoney,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    key: const ValueKey(
                                      'export_workspace_json_btn',
                                    ),
                                    onPressed: () => _exportPortableJsonBackup(
                                      context,
                                      profile,
                                    ),
                                    icon: const Icon(
                                      Icons.download_rounded,
                                      size: 16,
                                    ),
                                    label: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: AppText(
                                        'Export JSON',
                                        maxLines: 1,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    key: const ValueKey(
                                      'restore_workspace_json_btn',
                                    ),
                                    onPressed: () =>
                                        _openRestoreJsonDialog(context),
                                    icon: const Icon(
                                      Icons.upload_rounded,
                                      size: 16,
                                    ),
                                    label: const FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: AppText(
                                        'Restore JSON',
                                        maxLines: 1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                key: const ValueKey(
                                  'copy_workspace_backup_btn',
                                ),
                                onPressed: () => _copyWorkspaceBackupSummary(
                                  context,
                                  profile,
                                ),
                                icon: const Icon(
                                  Icons.copy_all_rounded,
                                  size: 17,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    StringConstants.copyWorkspaceBackupLabel,
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: TextButton.icon(
                                key: const ValueKey(
                                  'start_fresh_workspace_btn',
                                ),
                                onPressed: () => _confirmStartFresh(context),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.warning,
                                ),
                                icon: const Icon(
                                  Icons.cleaning_services_outlined,
                                  size: 16,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    'Clear Sample Data & Start Fresh',
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // ── 5. App Care & Smoothness (User-First View) ──────
                      _SectionCard(
                        title: StringConstants.systemHealthSectionTitle,
                        icon: Icons.verified_user_outlined,
                        accentColor: health.status == AppHealthStatus.healthy
                            ? AppColors.success
                            : AppColors.warning,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _DiagnosticMetricPill(
                                  label: 'App Status',
                                  value: health.userStatusLabel,
                                  accent:
                                      health.status == AppHealthStatus.healthy
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                                const _DiagnosticMetricPill(
                                  label: 'Saved Data',
                                  value: 'Safe on Device',
                                  accent: AppColors.success,
                                ),
                                _DiagnosticMetricPill(
                                  label: 'Vault Lock',
                                  value: health.securityAlerts == 0
                                      ? 'Protected'
                                      : 'Extra Care On',
                                  accent: AppColors.moduleVault,
                                ),
                                _DiagnosticMetricPill(
                                  label: 'Recent Hiccups',
                                  value: health.totalErrors == 0
                                      ? 'None'
                                      : '${health.totalErrors} Handled Safely',
                                  accent: health.totalErrors == 0
                                      ? AppColors.success
                                      : AppColors.warning,
                                ),
                              ],
                            ),
                            AppSpacing.gapH8,
                            AppText.caption(
                              health.userReassuranceMessage,
                              color: palette.caption,
                            ),
                            if (health.recentErrors.isNotEmpty) ...[
                              AppSpacing.gapH8,
                              Container(
                                padding: const EdgeInsets.all(AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: palette.card,
                                  borderRadius: AppRadius.radiusSm,
                                  border: Border.all(color: palette.border),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      health.recentErrors.last.userView.icon,
                                      size: 16,
                                      color: health
                                          .recentErrors
                                          .last
                                          .userView
                                          .accentColor,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          AppText.captionBold(
                                            health
                                                .recentErrors
                                                .last
                                                .userView
                                                .title,
                                            color: palette.heading,
                                          ),
                                          const SizedBox(height: 2),
                                          AppText.caption(
                                            health
                                                .recentErrors
                                                .last
                                                .userView
                                                .message,
                                            color: palette.caption,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            AppSpacing.gapH12,
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                key: const ValueKey(
                                  'copy_diagnostics_report_btn',
                                ),
                                onPressed: () =>
                                    _copyDiagnosticsReport(context, profile),
                                icon: const Icon(
                                  Icons.support_agent_rounded,
                                  size: 17,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    StringConstants.copyDiagnosticsLabel,
                                    maxLines: 1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // Your data & local Wi-Fi sync honesty card
                      _SectionCard(
                        title: 'Your data & Wi-Fi sync',
                        icon: Icons.wifi_rounded,
                        accentColor: AppColors.secondary,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'Everything stays privately in SQLite on this device by default. Optional sync runs only when you are on the same Wi-Fi as your Daily Life OS server.',
                              style: text.bodySmall?.copyWith(
                                color: palette.caption,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 8),
                            AppText(
                              'Vault passwords and warranty files are encrypted with AES-256-GCM before saving or syncing. No third-party cloud database or ad tracking is used.',
                              style: text.bodySmall?.copyWith(
                                color: palette.caption,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // Reset Preferences Button
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          children: [
                            TextButton.icon(
                              key: const ValueKey(
                                'reset_profile_preferences_btn',
                              ),
                              onPressed: () => context.read<ProfileBloc>().add(
                                const ResetProfilePreferences(),
                              ),
                              icon: const Icon(Icons.restore_rounded, size: 16),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AppText(
                                  StringConstants.resetDefaultsLabel,
                                  maxLines: 1,
                                ),
                              ),
                            ),
                            TextButton.icon(
                              key: const ValueKey('replay_onboarding_btn'),
                              onPressed: () {
                                Navigator.of(context).pop();
                                context.push('/onboarding?replay=1');
                              },
                              icon: const Icon(
                                Icons.waving_hand_outlined,
                                size: 16,
                              ),
                              label: const FittedBox(
                                fit: BoxFit.scaleDown,
                                child: AppText('Welcome setup', maxLines: 1),
                              ),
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
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color accentColor;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.accentColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surfaceMuted.withValues(
          alpha: palette.isDark ? 0.55 : 0.75,
        ),
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: accentColor.withValues(
                    alpha: palette.isDark ? 0.24 : 0.14,
                  ),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 14, color: accentColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  title,
                  style: text.titleSmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: palette.heading,
                  ),
                ),
              ),
            ],
          ),
          AppSpacing.gapH12,
          child,
        ],
      ),
    );
  }
}

class _PreferenceToggleTile extends StatelessWidget {
  final Key? switchKey;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PreferenceToggleTile({
    this.switchKey,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: palette.isDark ? 0.22 : 0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: iconColor),
        ),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText(
                title,
                style: text.titleSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.heading,
                ),
              ),
              const SizedBox(height: 2),
              AppText(
                subtitle,
                style: text.labelSmall?.copyWith(
                  fontSize: 11,
                  height: 1.3,
                  color: palette.caption,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Switch.adaptive(
          key: switchKey,
          value: value,
          activeTrackColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _ActionChipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChipButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            AppText(
              label,
              style: text.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: palette.heading,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeModeOption extends StatelessWidget {
  final Key? optionKey;
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeModeOption({
    this.optionKey,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Expanded(
      child: GestureDetector(
        key: optionKey,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : palette.card,
            borderRadius: AppRadius.radiusSm,
            border: Border.all(
              color: selected ? AppColors.primary : palette.border,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? AppColors.textWhite : palette.heading,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: AppText(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall?.copyWith(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: selected ? AppColors.textWhite : palette.heading,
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

class _DiagnosticMetricPill extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;

  const _DiagnosticMetricPill({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusSm,
        border: Border.all(color: palette.border),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            AppText.caption('$label: ', color: palette.caption),
            AppText.captionBold(value, color: palette.heading),
          ],
        ),
      ),
    );
  }
}
