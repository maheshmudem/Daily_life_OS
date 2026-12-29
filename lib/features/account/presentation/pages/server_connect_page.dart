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

class ServerConnectPage extends StatefulWidget {
  final AccountBloc? blocOverride;

  const ServerConnectPage({super.key, this.blocOverride});

  @override
  State<ServerConnectPage> createState() => _ServerConnectPageState();
}

class _ServerConnectPageState extends State<ServerConnectPage> {
  late final AccountBloc _bloc;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _joinCodeCtrl;
  bool _pendingContinue = false;

  @override
  void initState() {
    super.initState();
    _bloc = widget.blocOverride ?? sl<AccountBloc>();
    final existingServer = _bloc.state.server;
    _addressCtrl = TextEditingController(
      text: existingServer?.displayHost ?? '',
    );
    _joinCodeCtrl = TextEditingController(text: existingServer?.joinCode ?? '');
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _joinCodeCtrl.dispose();
    super.dispose();
  }

  void _connect() {
    setState(() => _pendingContinue = true);
    _bloc.add(
      ConnectToServerRequested(
        serverAddress: _addressCtrl.text.trim(),
        joinCode: _joinCodeCtrl.text.trim().isEmpty
            ? null
            : _joinCodeCtrl.text.trim(),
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
        listenWhen: (prev, curr) => prev.feedbackTick != curr.feedbackTick,
        listener: (context, state) {
          if (_pendingContinue &&
              state.errorMessage == null &&
              state.hasServer) {
            _pendingContinue = false;
            final router = GoRouter.maybeOf(context);
            if (router != null) {
              router.push('/account/sign-in');
            }
          } else if (state.errorMessage != null) {
            _pendingContinue = false;
          }
        },
        builder: (context, state) {
          final isChecking =
              state.isBusy &&
              state.activeAction == AccountActionType.connectServer;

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
                        StringConstants.accountConnectTitle,
                        style: text.headlineMedium?.copyWith(
                          color: palette.heading,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AppText(
                        StringConstants.accountConnectSubtitle,
                        style: text.bodyMedium?.copyWith(
                          color: palette.caption,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TextField(
                        key: const ValueKey('server_address_input'),
                        controller: _addressCtrl,
                        keyboardType: TextInputType.url,
                        autocorrect: false,
                        textInputAction: TextInputAction.next,
                        style: text.bodyMedium?.copyWith(
                          color: palette.heading,
                        ),
                        decoration: InputDecoration(
                          labelText: StringConstants.accountServerAddressLabel,
                          hintText: StringConstants.accountServerAddressHint,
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
                        key: const ValueKey('server_join_code_input'),
                        controller: _joinCodeCtrl,
                        textCapitalization: TextCapitalization.characters,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _connect(),
                        style: text.bodyMedium?.copyWith(
                          color: palette.heading,
                        ),
                        decoration: InputDecoration(
                          labelText: StringConstants.accountJoinCodeLabel,
                          hintText: StringConstants.accountJoinCodeHint,
                          helperText:
                              'Needed when creating a new account on this server.',
                          helperMaxLines: 2,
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
                      if (state.errorMessage != null) ...[
                        _StatusBanner(
                          color: AppColors.error,
                          icon: Icons.error_outline_rounded,
                          message: state.errorMessage!,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ] else if (state.hasServer) ...[
                        _StatusBanner(
                          color: AppColors.success,
                          icon: Icons.check_circle_outline_rounded,
                          message:
                              'Server found at ${state.server!.displayHost}, v${state.server!.version}',
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const ValueKey('server_connect_continue_btn'),
                          onPressed: isChecking ? null : _connect,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.textWhite,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                          ),
                          child: isChecking
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.textWhite,
                                  ),
                                )
                              : const AppText(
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
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String message;

  const _StatusBanner({
    required this.color,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: palette.isDark ? 0.16 : 0.08),
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: AppText(
              message,
              style: text.bodySmall?.copyWith(
                color: palette.heading,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
