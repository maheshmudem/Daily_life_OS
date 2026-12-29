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
import '../bloc/account_event.dart';
import '../bloc/account_state.dart';
import '../widgets/password_field.dart';

class RegisterPage extends StatefulWidget {
  final AccountBloc? blocOverride;

  const RegisterPage({super.key, this.blocOverride});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final AccountBloc _bloc;
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  late final TextEditingController _joinCodeCtrl;
  String? _localValidationError;

  @override
  void initState() {
    super.initState();
    _bloc = widget.blocOverride ?? sl<AccountBloc>();
    _joinCodeCtrl = TextEditingController(
      text: _bloc.state.server?.joinCode ?? '',
    );
    _bloc.add(const ClearAccountFeedback());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _joinCodeCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    final confirm = _confirmCtrl.text;
    final joinCode = _joinCodeCtrl.text.trim();

    if (name.isEmpty) {
      setState(() => _localValidationError = 'Enter your display name.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localValidationError = 'Enter a valid email address.');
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
    if (joinCode.isEmpty) {
      setState(
        () => _localValidationError =
            'Enter the join code printed when your server started.',
      );
      return;
    }
    setState(() => _localValidationError = null);
    _bloc.add(
      RegisterAccountRequested(
        email: email,
        password: password,
        displayName: name,
        joinCode: joinCode,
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
        listenWhen: (prev, curr) => prev.status != curr.status,
        listener: (context, state) {
          if (state.status == AccountStatus.needsRecoveryCodeBackup) {
            GoRouter.maybeOf(context)?.go('/account/recovery-code');
          }
        },
        builder: (context, state) {
          final isBusy =
              state.isBusy && state.activeAction == AccountActionType.register;
          final errorText = _localValidationError ?? state.errorMessage;
          final host = state.server?.displayHost ?? 'Local server';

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
                        StringConstants.accountCreateAccountTitle,
                        style: text.headlineMedium?.copyWith(
                          color: palette.heading,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppText(
                        'Creates an account on $host and generates your private recovery code.',
                        style: text.bodyMedium?.copyWith(
                          color: palette.caption,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        key: const ValueKey('register_name_input'),
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        style: text.bodyMedium?.copyWith(
                          color: palette.heading,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Name',
                          hintText: 'Your name',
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
                        key: const ValueKey('register_email_input'),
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
                      PasswordField(
                        fieldKey: const ValueKey('register_password_input'),
                        controller: _passwordCtrl,
                        label: 'Password',
                        showStrengthHint: true,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      PasswordField(
                        fieldKey: const ValueKey('register_confirm_input'),
                        controller: _confirmCtrl,
                        label: 'Confirm password',
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextField(
                        key: const ValueKey('register_join_code_input'),
                        controller: _joinCodeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        style: text.bodyMedium?.copyWith(
                          color: palette.heading,
                        ),
                        decoration: InputDecoration(
                          labelText: StringConstants.accountJoinCodeLabel,
                          hintText: StringConstants.accountJoinCodeHint,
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
                          key: const ValueKey('register_submit_btn'),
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
                                  StringConstants.accountCreateAccountAction,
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
