import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/services/screen_security_service.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../bloc/account_bloc.dart';
import '../bloc/account_event.dart';
import '../bloc/account_state.dart';

class RecoveryCodePage extends StatefulWidget {
  final AccountBloc? blocOverride;
  final String? codeOverride;

  const RecoveryCodePage({super.key, this.blocOverride, this.codeOverride});

  @override
  State<RecoveryCodePage> createState() => _RecoveryCodePageState();
}

class _RecoveryCodePageState extends State<RecoveryCodePage> {
  late final AccountBloc _bloc;
  bool _savedConfirmed = false;
  bool _isSavingFile = false;

  @override
  void initState() {
    super.initState();
    _bloc = widget.blocOverride ?? sl<AccountBloc>();
    if (sl.isRegistered<ScreenSecurityService>()) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && sl.isRegistered<ScreenSecurityService>()) {
          unawaited(sl<ScreenSecurityService>().setSecure(true));
        }
      });
    }
  }

  @override
  void dispose() {
    if (sl.isRegistered<ScreenSecurityService>()) {
      unawaited(sl<ScreenSecurityService>().setSecure(false));
    }
    super.dispose();
  }

  List<String> _codeLines(String code) {
    final groups = code.split('-').where((g) => g.isNotEmpty).toList();
    if (groups.length < 4) return [code];
    final lines = <String>[];
    for (var i = 0; i < groups.length; i += 4) {
      final end = (i + 4 > groups.length) ? groups.length : i + 4;
      lines.add(groups.sublist(i, end).join(' '));
    }
    return lines;
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    SnackbarUtils.showSuccess(
      context,
      StringConstants.accountCodeCopiedMessage,
    );
  }

  Future<void> _saveToFile(String code, String? email) async {
    if (_isSavingFile) return;
    setState(() => _isSavingFile = true);
    try {
      if (kIsWeb) {
        await _copyCode(code);
        return;
      }
      final dir = await getApplicationDocumentsDirectory();
      final filePath = p.join(dir.path, 'daily_life_os_recovery_code.txt');
      final content = StringBuffer()
        ..writeln('Daily Life OS — Account Recovery Code')
        ..writeln('Keep this file somewhere safe and private.')
        ..writeln(
          'You need this code to reset your password or restore encrypted backups.',
        )
        ..writeln()
        ..writeln(email != null ? 'Account: $email' : '')
        ..writeln('Recovery code: $code')
        ..writeln();
      await File(filePath).writeAsString(content.toString());
      if (!mounted) return;
      SnackbarUtils.showSuccess(
        context,
        'Saved daily_life_os_recovery_code.txt in app documents.',
      );
    } catch (_) {
      if (!mounted) return;
      await _copyCode(code);
    } finally {
      if (mounted) setState(() => _isSavingFile = false);
    }
  }

  void _finish() {
    _bloc.add(const ConfirmRecoveryCodeSaved());
    GoRouter.maybeOf(context)?.go('/account');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return PopScope(
      canPop: _savedConfirmed,
      child: Scaffold(
        backgroundColor: palette.scaffold,
        body: BlocBuilder<AccountBloc, AccountState>(
          bloc: _bloc,
          builder: (context, state) {
            final code =
                widget.codeOverride ??
                state.pendingRecoveryCode ??
                'A1B2-C3D4-E5F6-0718-9A0B-1C2D-3E4F-5061-7283-94A5-B6C7-D8E9-F012-3456-789A-BCDE';
            final lines = _codeLines(code);

            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          StringConstants.accountSaveRecoveryTitle,
                          style: text.headlineMedium?.copyWith(
                            color: palette.heading,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AppText(
                          StringConstants.accountSaveRecoverySubtitle,
                          style: text.bodyMedium?.copyWith(
                            color: palette.caption,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        // The single bold emphasis moment: filled violet code card
                        Container(
                          key: const ValueKey('recovery_code_card'),
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: const BoxDecoration(
                            color: AppColors.moduleVault,
                            borderRadius: AppRadius.radiusLg,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.vpn_key_outlined,
                                    size: 18,
                                    color: AppColors.textWhite,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: AppText(
                                      'Recovery code',
                                      style: text.labelLarge?.copyWith(
                                        color: AppColors.textWhite.withValues(
                                          alpha: 0.90,
                                        ),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              for (var i = 0; i < lines.length; i++) ...[
                                if (i > 0) const SizedBox(height: 6),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: AppText(
                                    lines[i],
                                    style: text.monoCode.copyWith(
                                      color: AppColors.textWhite,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.1,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                key: const ValueKey('recovery_copy_btn'),
                                onPressed: () => _copyCode(code),
                                icon: const Icon(Icons.copy_rounded, size: 18),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    StringConstants.accountCopyCodeAction,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.heading,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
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
                                key: const ValueKey('recovery_save_file_btn'),
                                onPressed: _isSavingFile
                                    ? null
                                    : () =>
                                          _saveToFile(code, state.user?.email),
                                icon: const Icon(
                                  Icons.download_outlined,
                                  size: 18,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: AppText(
                                    StringConstants.accountSaveFileAction,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: palette.heading,
                                  side: BorderSide(color: palette.border),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 12,
                                  ),
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: AppRadius.radiusMd,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withValues(
                              alpha: palette.isDark ? 0.14 : 0.08,
                            ),
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(
                              color: AppColors.warning.withValues(alpha: 0.35),
                            ),
                          ),
                          child: AppText(
                            'If you lose both your password and this code, your encrypted backups cannot be recovered.',
                            style: text.bodySmall?.copyWith(
                              color: palette.heading,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),

                        Material(
                          color: palette.card,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.radiusMd,
                            side: BorderSide(color: palette.border),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: CheckboxListTile(
                            key: const ValueKey('recovery_saved_checkbox'),
                            value: _savedConfirmed,
                            onChanged: (val) =>
                                setState(() => _savedConfirmed = val ?? false),
                            activeColor: AppColors.primary,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: AppText(
                              StringConstants.accountRecoverySavedCheckbox,
                              style: text.bodyMedium?.copyWith(
                                color: palette.heading,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),

                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            key: const ValueKey('recovery_continue_btn'),
                            onPressed: _savedConfirmed ? _finish : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.textWhite,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.radiusMd,
                              ),
                            ),
                            child: const AppText(
                              StringConstants.accountContinueAction,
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
      ),
    );
  }
}
