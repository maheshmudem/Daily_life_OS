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

class SignInPage extends StatefulWidget {
  final AccountBloc? blocOverride;

  const SignInPage({super.key, this.blocOverride});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  late final AccountBloc _bloc;
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passwordCtrl = TextEditingController();
  String? _localValidationError;

  @override
  void initState() {
    super.initState();
    _bloc = widget.blocOverride ?? sl<AccountBloc>();
    _bloc.add(const ClearAccountFeedback());
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _localValidationError = 'Enter a valid email address.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _localValidationError = 'Enter your password.');
      return;
    }
    setState(() => _localValidationError = null);
    _bloc.add(SignInRequested(email: email, password: password));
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
      ),
      body: BlocConsumer<AccountBloc, AccountState>(
        bloc: _bloc,
        listenWhen: (prev, curr) =>
            prev.status != curr.status ||
            prev.feedbackTick != curr.feedbackTick,
        listener: (context, state) {
          if (state.status == AccountStatus.signedIn &&
              state.errorMessage == null) {
            GoRouter.maybeOf(context)?.go('/account');
          }
        },
        builder: (context, state) {
          final isBusy =
              state.isBusy && state.activeAction == AccountActionType.signIn;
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
                        StringConstants.accountSignInTitle,
                        style: text.headlineMedium?.copyWith(
                          color: palette.heading,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          AppText(
                            'Connected to $host',
                            style: text.bodyMedium?.copyWith(
                              color: palette.caption,
                            ),
                          ),
                          InkWell(
                            onTap: () => GoRouter.maybeOf(
                              context,
                            )?.push('/account/connect'),
                            borderRadius: AppRadius.radiusSm,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              ),
                              child: AppText(
                                'Change server',
                                style: text.labelMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        key: const ValueKey('sign_in_email_input'),
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.email],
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
                        fieldKey: const ValueKey('sign_in_password_input'),
                        controller: _passwordCtrl,
                        label: 'Password',
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          key: const ValueKey('sign_in_forgot_password_btn'),
                          onPressed: () => GoRouter.maybeOf(
                            context,
                          )?.push('/account/forgot-password'),
                          child: const AppText(
                            StringConstants.accountForgotPasswordLink,
                          ),
                        ),
                      ),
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
                          key: const ValueKey('sign_in_submit_btn'),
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
                                  StringConstants.accountSignInAction,
                                ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          children: [
                            AppText(
                              'New here?',
                              style: text.bodySmall?.copyWith(
                                color: palette.caption,
                              ),
                            ),
                            TextButton(
                              key: const ValueKey('sign_in_go_register_btn'),
                              onPressed: () => GoRouter.maybeOf(
                                context,
                              )?.push('/account/register'),
                              child: const AppText(
                                StringConstants.accountCreateAccountAction,
                              ),
                            ),
                          ],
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
