import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../bloc/account_bloc.dart';
import '../bloc/account_state.dart';

/// Entry card displayed inside the Profile settings sheet.
///
/// Shows either an optional sign-in invitation ("Back up and sync") when signed
/// out, or the active user's email, last backup status, and a "Manage account"
/// shortcut when signed in.
class AccountEntryCard extends StatelessWidget {
  final VoidCallback? onBeforeNavigate;

  const AccountEntryCard({super.key, this.onBeforeNavigate});

  String _backupStatusLabel(int? lastBackupAtMs) {
    if (lastBackupAtMs == null || lastBackupAtMs <= 0) {
      return 'Not backed up yet';
    }
    final diff = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(lastBackupAtMs),
    );
    if (diff.inMinutes < 2) return 'Backed up just now';
    if (diff.inMinutes < 60) return 'Backed up ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Backed up ${diff.inHours}h ago';
    return 'Backed up ${diff.inDays}d ago';
  }

  void _navigate(BuildContext context, String route) {
    final router = GoRouter.maybeOf(context);
    onBeforeNavigate?.call();
    if (router != null) {
      router.push(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<AccountBloc>()) {
      return _buildSignedOutBody(context, hasServer: false);
    }

    return BlocBuilder<AccountBloc, AccountState>(
      bloc: sl<AccountBloc>(),
      builder: (context, state) {
        if (state.isSignedIn && state.user != null) {
          return _buildSignedInBody(context, state);
        }
        return _buildSignedOutBody(context, hasServer: state.hasServer);
      },
    );
  }

  Widget _buildSignedOutBody(BuildContext context, {required bool hasServer}) {
    final palette = context.palette;
    final text = context.text;

    return Container(
      key: const ValueKey('account_entry_card_signed_out'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: palette.isDark ? 0.20 : 0.10,
                  ),
                  borderRadius: AppRadius.radiusSm,
                ),
                child: const Icon(
                  Icons.cloud_done_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppText(
                  StringConstants.accountBackUpAndSyncTitle,
                  style: text.titleSmall?.copyWith(
                    color: palette.heading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppText(
            StringConstants.accountBackUpAndSyncSubtitle,
            style: text.bodySmall?.copyWith(
              color: palette.caption,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const ValueKey('account_entry_sign_in_btn'),
                  onPressed: () => _navigate(
                    context,
                    hasServer ? '/account/sign-in' : '/account/connect',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.radiusMd,
                    ),
                  ),
                  child: const AppText(StringConstants.accountSignInAction),
                ),
              ),
              if (hasServer) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const ValueKey('account_entry_server_btn'),
                  onPressed: () => _navigate(context, '/account/connect'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: palette.heading,
                    side: BorderSide(color: palette.border),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.radiusMd,
                    ),
                  ),
                  child: const AppText('Server'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSignedInBody(BuildContext context, AccountState state) {
    final palette = context.palette;
    final text = context.text;
    final user = state.user!;
    final initial = user.displayName.isNotEmpty
        ? user.displayName[0].toUpperCase()
        : (user.email.isNotEmpty ? user.email[0].toUpperCase() : 'U');

    return Container(
      key: const ValueKey('account_entry_card_signed_in'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: AppRadius.radiusMd,
                ),
                alignment: Alignment.center,
                child: AppText(
                  initial,
                  style: text.titleMedium?.copyWith(
                    color: AppColors.textWhite,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      user.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        color: palette.heading,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    AppText(
                      user.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.caption.copyWith(color: palette.caption),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(
                user.lastBackupAtMs != null
                    ? Icons.check_circle_outline_rounded
                    : Icons.cloud_upload_outlined,
                size: 16,
                color: user.lastBackupAtMs != null
                    ? AppColors.success
                    : palette.caption,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: AppText(
                  _backupStatusLabel(user.lastBackupAtMs),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.caption.copyWith(color: palette.body),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              key: const ValueKey('account_entry_manage_btn'),
              onPressed: () => _navigate(
                context,
                state.status == AccountStatus.needsRecoveryCodeBackup
                    ? '/account/recovery-code'
                    : '/account',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.radiusMd,
                ),
              ),
              child: const AppText(StringConstants.accountManageAction),
            ),
          ),
        ],
      ),
    );
  }
}
