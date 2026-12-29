import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

class ForgotPasswordPage extends StatefulWidget {
  final AccountBloc? blocOverride;

  const ForgotPasswordPage({super.key, this.blocOverride});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  late final AccountBloc _bloc;
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _codeCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  String? _localValidationError;
  bool _pendingReset = false;

  @override
  void initState() {
    super.initState();
    _bloc = widget.blocOverride ?? sl<AccountBloc>();
    _bloc.add(const ClearAccountFeedback());
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    final code = _codeCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;

    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localValidationError = 'Enter your account email.');
      return;
    }
    if (AccountCrypto.normalizeRecoveryCode(code) == null) {
      setState(
        () => _localValidationError =
            'Enter all 64 letters and numbers from your recovery code.',
      );
      return;
    }
    if (password.length < 8) {
      setState(
        () => _localValidationError = 'Use at least 8 characters for password.',
      );
      return;
    }
    if (password != confirm) {
      setState(() => _localValidationError = 'Both passwords need to match.');
      return;
    }
    setState(() {
      _localValidationError = null;
      _pendingReset = true;
    });
    _bloc.add(
      ResetPasswordRequested(
        email: email,
        recoveryCode: code,
        newPassword: password,
      ),
    );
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
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: BlocConsumer<AccountBloc, AccountState>(
        bloc: _bloc,
        listenWhen: (prev, curr) => prev.feedbackTick != curr.feedbackTick,
        listener: (context, state) {
          if (_pendingReset && state.errorMessage == null) {
            _pendingReset = false;
            SnackbarUtils.showSuccess(
              context,
              state.successMessage ??
                  'Password reset. Sign in with your new password.',
            );
            Navigator.of(context).maybePop();
          } else if (state.errorMessage != null) {
            _pendingReset = false;
          }
        },
        builder: (context, state) {
          final isBusy =
              state.isBusy &&
              state.activeAction == AccountActionType.resetPassword;
          final errorText = _localValidationError ?? state.errorMessage;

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
                      AppText(
                        StringConstants.accountResetPasswordTitle,
                        style: text.headlineMedium?.copyWith(
                          color: palette.heading,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppText(
                        StringConstants.accountResetPasswordSubtitle,
                        style: text.bodyMedium?.copyWith(
                          color: palette.caption,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        key: const ValueKey('forgot_email_input'),
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        style: text.bodyMedium?.copyWith(
                          color: palette.heading,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Email',
                          hintText: 'you@home.lan',
                          filled: true,
                          fillColor: palette.card,
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.radiusMd,
                            borderSide: BorderSide(color: palette.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.radiusMd,
                            borderSide: BorderSide(color: palette.border),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: AppRadius.radiusMd,
                            borderSide: BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        key: const ValueKey('forgot_recovery_code_input'),
                        controller: _codeCtrl,
                        minLines: 2,
                        maxLines: 4,
                        autocorrect: false,
                        textCapitalization: TextCapitalization.characters,
                        style: text.monoCode.copyWith(
                          color: palette.heading,
                          fontSize: 13.5,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Recovery code',
                          hintText: 'A1B2-C3D4-E5F6-...',
                          filled: true,
                          fillColor: palette.card,
                          border: OutlineInputBorder(
                            borderRadius: AppRadius.radiusMd,
                            borderSide: BorderSide(color: palette.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: AppRadius.radiusMd,
                            borderSide: BorderSide(color: palette.border),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderRadius: AppRadius.radiusMd,
                            borderSide: BorderSide(
                              color: AppColors.moduleVault,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        fieldKey: const ValueKey('forgot_new_password_input'),
                        controller: _passwordCtrl,
                        label: 'New password',
                        showStrengthHint: true,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        fieldKey: const ValueKey(
                          'forgot_confirm_password_input',
                        ),
                        controller: _confirmCtrl,
                        label: 'Confirm new password',
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (errorText != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.error.withValues(
                              alpha: palette.isDark ? 0.16 : 0.08,
                            ),
                            borderRadius: AppRadius.radiusMd,
                            border: Border.all(
                              color: AppColors.error.withValues(alpha: 0.35),
                            ),
                          ),
                          child: AppText(
                            errorText,
                            style: text.bodySmall?.copyWith(
                              color: palette.heading,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const ValueKey('forgot_submit_btn'),
                          onPressed: isBusy ? null : _submit,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textWhite,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                          ),
                          child: isBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.textWhite,
                                  ),
                                )
                              : const AppText(
                                  StringConstants.accountResetPasswordAction,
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
