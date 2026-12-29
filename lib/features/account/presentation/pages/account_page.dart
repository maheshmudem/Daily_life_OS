import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/security/account_crypto.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../bloc/account_bloc.dart';
import '../bloc/account_event.dart';
import '../bloc/account_state.dart';
import '../widgets/password_field.dart';
import '../widgets/session_tile.dart';

class AccountPage extends StatefulWidget {
  final AccountBloc? blocOverride;

  const AccountPage({super.key, this.blocOverride});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late final AccountBloc _bloc;
  bool _sessionsExpanded = false;

  @override
  void initState() {
    super.initState();
    _bloc = widget.blocOverride ?? sl<AccountBloc>();
    if (_bloc.state.status == AccountStatus.signedIn) {
      _bloc.add(const RefreshAccountProfileRequested());
      _bloc.add(const LoadSessionsRequested());
    }
  }

  String _backupLabel(int? lastBackupAtMs) {
    if (lastBackupAtMs == null || lastBackupAtMs <= 0) {
      return 'No backup saved on this server yet';
    }
    final diff = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(lastBackupAtMs),
    );
    if (diff.inMinutes < 2) return 'Backed up just now';
    if (diff.inMinutes < 60) return 'Backed up ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Backed up ${diff.inHours}h ago';
    return 'Backed up ${diff.inDays}d ago';
  }

  Future<void> _showEditNameDialog(String currentName) async {
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: currentName),
    );
    if (updated != null && updated.isNotEmpty) {
      _bloc.add(UpdateAccountNameRequested(updated));
    }
  }

  Future<void> _showChangePasswordDialog() async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _ChangePasswordDialog(),
    );
    if (result != null) {
      _bloc.add(
        ChangePasswordRequested(
          currentPassword: result.$1,
          newPassword: result.$2,
        ),
      );
    }
  }

  Future<void> _showRecoveryCodeUnlockDialog({
    required bool restoreAfterUnlock,
  }) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) =>
          _RecoveryCodeUnlockDialog(restoreAfterUnlock: restoreAfterUnlock),
    );
    if (code != null) {
      if (restoreAfterUnlock) {
        _bloc.add(RestoreWorkspaceRequested(recoveryCode: code));
      } else {
        _bloc.add(SaveRecoveryCodeRequested(code));
      }
    }
  }

  Future<void> _confirmRestore(AccountState state) async {
    if (!state.hasBackupKey) {
      await _showRecoveryCodeUnlockDialog(restoreAfterUnlock: true);
      return;
    }
    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final palette = ctx.palette;
        final text = ctx.text;
        return AlertDialog(
          backgroundColor: palette.card,
          title: AppText(
            'Restore from backup?',
            style: text.titleLarge?.copyWith(color: palette.heading),
          ),
          content: AppText(
            'This replaces the habits, tasks, notes, and spending currently on this device with your latest encrypted backup.',
            style: text.bodyMedium?.copyWith(color: palette.body, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const AppText('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const AppText(StringConstants.accountRestoreAction),
            ),
          ],
        );
      },
    );
    if (proceed == true) {
      _bloc.add(const RestoreWorkspaceRequested());
    }
  }

  Future<void> _showDeleteAccountDialog() async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (password != null) {
      _bloc.add(DeleteAccountRequested(password: password));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Scaffold(
      backgroundColor: palette.scaffold,
      appBar: AppBar(
        backgroundColor: palette.scaffold,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: 'Back',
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
          StringConstants.accountTitle,
          style: text.titleLarge?.copyWith(
            color: palette.heading,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: BlocConsumer<AccountBloc, AccountState>(
        bloc: _bloc,
        listenWhen: (prev, curr) =>
            prev.feedbackTick != curr.feedbackTick ||
            prev.status != curr.status,
        listener: (context, state) {
          if (state.errorMessage != null) {
            SnackbarUtils.showError(context, state.errorMessage!);
          } else if (state.successMessage != null) {
            SnackbarUtils.showSuccess(context, state.successMessage!);
          }
          if (state.status == AccountStatus.signedOut) {
            final router = GoRouter.maybeOf(context);
            if (router != null) {
              router.go('/');
            }
          }
        },
        builder: (context, state) {
          final user = state.user;
          if (user == null) {
            return SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        'You are not signed in.',
                        style: text.titleMedium?.copyWith(
                          color: palette.heading,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () =>
                            GoRouter.maybeOf(context)?.go('/account/connect'),
                        child: const AppText(
                          StringConstants.accountSignInAction,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final initial = user.displayName.isNotEmpty
              ? user.displayName[0].toUpperCase()
              : (user.email.isNotEmpty ? user.email[0].toUpperCase() : 'U');
          final isBackingUp =
              state.isBusy && state.activeAction == AccountActionType.backup;
          final isRestoring =
              state.isBusy && state.activeAction == AccountActionType.restore;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Identity Header
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: AppRadius.radiusLg,
                          border: Border.all(color: palette.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: AppRadius.radiusMd,
                              ),
                              alignment: Alignment.center,
                              child: AppText(
                                initial,
                                style: text.titleLarge?.copyWith(
                                  color: AppColors.textWhite,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppText(
                                    user.displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleMedium?.copyWith(
                                      color: palette.heading,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  AppText(
                                    user.email,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.bodySmall?.copyWith(
                                      color: palette.caption,
                                    ),
                                  ),
                                  if (state.server != null) ...[
                                    const SizedBox(height: 2),
                                    AppText(
                                      state.server!.displayHost,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.caption.copyWith(
                                        color: palette.caption,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            TextButton(
                              key: const ValueKey('account_edit_name_btn'),
                              onPressed: state.isBusy
                                  ? null
                                  : () => _showEditNameDialog(user.displayName),
                              child: const AppText('Edit'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Encrypted Backup Section
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: AppRadius.radiusLg,
                          border: Border.all(color: palette.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              StringConstants.accountBackupSectionTitle,
                              style: text.titleSmall?.copyWith(
                                color: palette.heading,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  user.lastBackupAtMs != null
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.cloud_upload_outlined,
                                  size: 18,
                                  color: user.lastBackupAtMs != null
                                      ? AppColors.success
                                      : palette.caption,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: AppText(
                                    _backupLabel(user.lastBackupAtMs),
                                    style: text.bodySmall?.copyWith(
                                      color: palette.body,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (!state.hasBackupKey) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.warning.withValues(
                                    alpha: palette.isDark ? 0.14 : 0.08,
                                  ),
                                  borderRadius: AppRadius.radiusSm,
                                  border: Border.all(
                                    color: AppColors.warning.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: AppText(
                                  'Enter your recovery code once on this device to back up or restore.',
                                  style: text.caption.copyWith(
                                    color: palette.heading,
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    key: const ValueKey(
                                      'account_backup_now_btn',
                                    ),
                                    onPressed: state.isBusy
                                        ? null
                                        : () {
                                            if (!state.hasBackupKey) {
                                              _showRecoveryCodeUnlockDialog(
                                                restoreAfterUnlock: false,
                                              );
                                            } else {
                                              _bloc.add(
                                                const BackUpWorkspaceRequested(),
                                              );
                                            }
                                          },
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
                                    child: isBackingUp
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.textWhite,
                                            ),
                                          )
                                        : const FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: AppText(
                                              StringConstants
                                                  .accountBackUpNowAction,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: OutlinedButton(
                                    key: const ValueKey('account_restore_btn'),
                                    onPressed: state.isBusy
                                        ? null
                                        : () => _confirmRestore(state),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: palette.heading,
                                      side: BorderSide(color: palette.border),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: AppRadius.radiusMd,
                                      ),
                                    ),
                                    child: isRestoring
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: AppText(
                                              StringConstants
                                                  .accountRestoreAction,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Security Section (Change Password + Signed-in Devices)
                      Container(
                        decoration: BoxDecoration(
                          color: palette.card,
                          borderRadius: AppRadius.radiusLg,
                          border: Border.all(color: palette.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.md,
                                AppSpacing.md,
                                4,
                              ),
                              child: AppText(
                                StringConstants.accountSecuritySectionTitle,
                                style: text.titleSmall?.copyWith(
                                  color: palette.heading,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                key: const ValueKey(
                                  'account_change_password_tile',
                                ),
                                leading: const Icon(
                                  Icons.lock_reset_rounded,
                                  color: AppColors.primary,
                                ),
                                title: AppText(
                                  StringConstants.accountChangePasswordTitle,
                                  style: text.bodyMedium?.copyWith(
                                    color: palette.heading,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.chevron_right_rounded,
                                  color: palette.caption,
                                ),
                                onTap: state.isBusy
                                    ? null
                                    : _showChangePasswordDialog,
                              ),
                            ),
                            Divider(height: 1, color: palette.divider),
                            Material(
                              type: MaterialType.transparency,
                              child: ListTile(
                                key: const ValueKey('account_sessions_tile'),
                                leading: const Icon(
                                  Icons.devices_rounded,
                                  color: AppColors.moduleNotes,
                                ),
                                title: AppText(
                                  state.sessions.isEmpty
                                      ? StringConstants
                                            .accountSignedInDevicesTitle
                                      : '${StringConstants.accountSignedInDevicesTitle} (${state.sessions.length})',
                                  style: text.bodyMedium?.copyWith(
                                    color: palette.heading,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                trailing: Icon(
                                  _sessionsExpanded
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  color: palette.caption,
                                ),
                                onTap: () {
                                  setState(
                                    () =>
                                        _sessionsExpanded = !_sessionsExpanded,
                                  );
                                  if (_sessionsExpanded) {
                                    _bloc.add(const LoadSessionsRequested());
                                  }
                                },
                              ),
                            ),
                            if (_sessionsExpanded)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.md,
                                  4,
                                  AppSpacing.md,
                                  AppSpacing.md,
                                ),
                                child: Column(
                                  children: [
                                    if (state.isBusy &&
                                        state.activeAction ==
                                            AccountActionType.loadSessions)
                                      const Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        child: Center(
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                      )
                                    else if (state.sessions.isEmpty)
                                      AppText(
                                        'No active devices reported.',
                                        style: text.bodySmall?.copyWith(
                                          color: palette.caption,
                                        ),
                                      )
                                    else
                                      for (
                                        var i = 0;
                                        i < state.sessions.length;
                                        i++
                                      ) ...[
                                        if (i > 0) const SizedBox(height: 8),
                                        SessionTile(
                                          session: state.sessions[i],
                                          isBusy: state.isBusy,
                                          onRevoke: state.sessions[i].isCurrent
                                              ? null
                                              : () => _bloc.add(
                                                  RevokeSessionRequested(
                                                    state.sessions[i].deviceId,
                                                  ),
                                                ),
                                        ),
                                      ],
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Sign Out & Delete Account
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          key: const ValueKey('account_sign_out_btn'),
                          onPressed: state.isBusy
                              ? null
                              : () => _bloc.add(const SignOutRequested()),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.heading,
                            side: BorderSide(color: palette.border),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                          ),
                          child: const AppText(
                            StringConstants.accountSignOutAction,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          key: const ValueKey('account_delete_btn'),
                          onPressed: state.isBusy
                              ? null
                              : _showDeleteAccountDialog,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const AppText(
                            StringConstants.accountDeleteAccountAction,
                          ),
                        ),
                      ),
                    ],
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

class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return AlertDialog(
      backgroundColor: palette.card,
      title: AppText(
        'Edit name',
        style: text.titleLarge?.copyWith(color: palette.heading),
      ),
      content: TextField(
        key: const ValueKey('edit_account_name_input'),
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Display name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('edit_account_name_save_btn'),
          onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
          child: const AppText('Save name'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final TextEditingController _currentCtrl = TextEditingController();
  final TextEditingController _nextCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _nextCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return AlertDialog(
      backgroundColor: palette.card,
      title: AppText(
        StringConstants.accountChangePasswordTitle,
        style: text.titleLarge?.copyWith(color: palette.heading),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Changing your password signs out your other devices.',
              style: text.bodySmall?.copyWith(color: palette.caption),
            ),
            const SizedBox(height: 12),
            PasswordField(
              fieldKey: const ValueKey('change_pw_current_input'),
              controller: _currentCtrl,
              label: 'Current password',
            ),
            const SizedBox(height: 10),
            PasswordField(
              fieldKey: const ValueKey('change_pw_new_input'),
              controller: _nextCtrl,
              label: 'New password',
              showStrengthHint: true,
            ),
            const SizedBox(height: 10),
            PasswordField(
              fieldKey: const ValueKey('change_pw_confirm_input'),
              controller: _confirmCtrl,
              label: 'Confirm new password',
              textInputAction: TextInputAction.done,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              AppText(
                _error!,
                style: text.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('change_pw_submit_btn'),
          onPressed: () {
            if (_currentCtrl.text.isEmpty) {
              setState(() => _error = 'Enter your current password.');
              return;
            }
            if (_nextCtrl.text.length < 8) {
              setState(() => _error = 'New password needs 8+ characters.');
              return;
            }
            if (_nextCtrl.text != _confirmCtrl.text) {
              setState(() => _error = 'New passwords must match.');
              return;
            }
            Navigator.of(context).pop((_currentCtrl.text, _nextCtrl.text));
          },
          child: const AppText('Update password'),
        ),
      ],
    );
  }
}

class _RecoveryCodeUnlockDialog extends StatefulWidget {
  final bool restoreAfterUnlock;

  const _RecoveryCodeUnlockDialog({required this.restoreAfterUnlock});

  @override
  State<_RecoveryCodeUnlockDialog> createState() =>
      _RecoveryCodeUnlockDialogState();
}

class _RecoveryCodeUnlockDialogState extends State<_RecoveryCodeUnlockDialog> {
  final TextEditingController _codeCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return AlertDialog(
      backgroundColor: palette.card,
      title: AppText(
        'Enter recovery code',
        style: text.titleLarge?.copyWith(color: palette.heading),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'Backups are encrypted with your recovery code so the server cannot read them.',
              style: text.bodySmall?.copyWith(color: palette.caption),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('unlock_backup_code_input'),
              controller: _codeCtrl,
              minLines: 2,
              maxLines: 4,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              style: text.monoCode.copyWith(
                color: palette.heading,
                fontSize: 13,
              ),
              decoration: const InputDecoration(
                labelText: 'Recovery code',
                hintText: 'A1B2-C3D4-E5F6-...',
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              AppText(
                _error!,
                style: text.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('unlock_backup_submit_btn'),
          onPressed: () {
            if (AccountCrypto.normalizeRecoveryCode(_codeCtrl.text) == null) {
              setState(
                () =>
                    _error = 'Enter all 64 letters and numbers from your code.',
              );
              return;
            }
            Navigator.of(context).pop(_codeCtrl.text.trim());
          },
          child: AppText(widget.restoreAfterUnlock ? 'Restore' : 'Unlock'),
        ),
      ],
    );
  }
}

class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final TextEditingController _passwordCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return AlertDialog(
      backgroundColor: palette.card,
      title: AppText(
        'Delete account from server?',
        style: text.titleLarge?.copyWith(color: AppColors.error),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText(
              'This permanently removes your account and encrypted backups from your local server. Your local data stays on this phone.',
              style: text.bodySmall?.copyWith(color: palette.body, height: 1.4),
            ),
            const SizedBox(height: 12),
            PasswordField(
              fieldKey: const ValueKey('delete_account_password_input'),
              controller: _passwordCtrl,
              label: 'Current password',
              textInputAction: TextInputAction.done,
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              AppText(
                _error!,
                style: text.bodySmall?.copyWith(color: AppColors.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('delete_account_confirm_btn'),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.textWhite,
          ),
          onPressed: () {
            if (_passwordCtrl.text.isEmpty) {
              setState(() => _error = 'Enter your current password.');
              return;
            }
            Navigator.of(context).pop(_passwordCtrl.text);
          },
          child: const AppText(StringConstants.accountDeleteAccountAction),
        ),
      ],
    );
  }
}
