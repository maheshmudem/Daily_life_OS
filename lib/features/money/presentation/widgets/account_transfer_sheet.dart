import 'package:flutter/material.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_select_field.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/money_account_entity.dart';
import '../bloc/money_bloc.dart';

/// Modal sheet to transfer funds between [MoneyAccountEntity] accounts and
/// log an auditable transfer entry in Money activity.
class AccountTransferSheet extends StatefulWidget {
  const AccountTransferSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<MoneyBloc>();
    HapticFeedback.selectionClick();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: const AccountTransferSheet()),
    );
  }

  @override
  State<AccountTransferSheet> createState() => _AccountTransferSheetState();
}

class _AccountTransferSheetState extends State<AccountTransferSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  int? _fromAccountId;
  int? _toAccountId;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _ensureDefaultSelection(List<MoneyAccountEntity> accounts) {
    if (accounts.length < 2) return;
    final ids = accounts.map((a) => a.id).toSet();
    if (_fromAccountId == null || !ids.contains(_fromAccountId)) {
      _fromAccountId = accounts.first.id;
    }
    if (_toAccountId == null ||
        !ids.contains(_toAccountId) ||
        _toAccountId == _fromAccountId) {
      _toAccountId = accounts.firstWhere((a) => a.id != _fromAccountId).id;
    }
  }

  void _swapAccounts() {
    HapticFeedback.selectionClick();
    setState(() {
      final tmp = _fromAccountId;
      _fromAccountId = _toAccountId;
      _toAccountId = tmp;
    });
  }

  void _submitTransfer(BuildContext context) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_fromAccountId == null || _toAccountId == null) return;
    if (_fromAccountId == _toAccountId) {
      SnackbarUtils.showError(
        context,
        StringConstants.transferSameAccountError,
      );
      return;
    }

    final amount = double.parse(_amountController.text.trim());
    HapticFeedback.mediumImpact();
    context.read<MoneyBloc>().add(
      TransferBetweenAccounts(
        fromAccountId: _fromAccountId!,
        toAccountId: _toAccountId!,
        amount: amount,
        note: _noteController.text.trim(),
      ),
    );
    Navigator.of(context).pop();
    SnackbarUtils.showSuccess(
      context,
      '${StringConstants.transferSuccessMessage} (${CurrencyUtils.format(amount)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.md,
        AppSpacing.pageGutter,
        bottomInset + AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.topXxl,
      ),
      child: BlocBuilder<MoneyBloc, MoneyState>(
        builder: (context, state) {
          final accounts = state is MoneyLoaded
              ? state.accounts
              : const <MoneyAccountEntity>[];
          _ensureDefaultSelection(accounts);

          return Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                  Row(
                    children: [
                      Container(
                        width: AppSpacing.xxxl,
                        height: AppSpacing.xxxl,
                        decoration: BoxDecoration(
                          color: AppColors.moduleMoney.withValues(alpha: 0.12),
                          borderRadius: AppRadius.borderMd,
                        ),
                        child: const Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.moduleMoney,
                          size: AppSpacing.lg,
                        ),
                      ),
                      AppSpacing.gapW12,
                      Expanded(
                        child: AppText(
                          StringConstants.transferBetweenAccounts,
                          style: context.text.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: palette.heading,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: palette.caption),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  AppSpacing.gapH16,
                  if (accounts.length < 2)
                    Container(
                      width: double.infinity,
                      padding: AppSpacing.edgeInsetsAllLg,
                      decoration: BoxDecoration(
                        color: palette.surfaceMuted,
                        borderRadius: AppRadius.borderLg,
                        border: Border.all(color: palette.border),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_outlined,
                            color: AppColors.moduleMoney,
                            size: AppSpacing.xxl,
                          ),
                          AppSpacing.gapH8,
                          AppText(
                            StringConstants.transferInsufficientAccounts,
                            textAlign: TextAlign.center,
                            style: context.text.bodyMedium?.copyWith(
                              color: palette.heading,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    // Source Account (modern thumb-zone bottom-sheet selector)
                    AppSelectField<int>(
                      key: ValueKey('transfer_from_$_fromAccountId'),
                      label: StringConstants.transferFromLabel,
                      sheetTitle: 'Transfer from',
                      value: _fromAccountId,
                      prefixIcon: Icons.call_made_rounded,
                      accentColor: AppColors.error,
                      options: accounts
                          .map(
                            (acc) => AppSelectOption<int>(
                              value: acc.id,
                              label: acc.name,
                              subtitle: MoneyAccountType.label(acc.type),
                              trailingText: CurrencyUtils.format(acc.balance),
                              icon: Icons.account_balance_wallet_outlined,
                              tintColor: AppColors.error,
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _fromAccountId = val),
                    ),
                    AppSpacing.gapH8,
                    Center(
                      child: IconButton.filledTonal(
                        key: const ValueKey('transfer_swap_accounts_btn'),
                        tooltip: StringConstants.transfer,
                        onPressed: _swapAccounts,
                        icon: const Icon(Icons.swap_vert_rounded),
                      ),
                    ),
                    AppSpacing.gapH8,
                    // Destination Account
                    AppSelectField<int>(
                      key: ValueKey('transfer_to_$_toAccountId'),
                      label: StringConstants.transferToLabel,
                      sheetTitle: 'Transfer to',
                      value: _toAccountId,
                      prefixIcon: Icons.call_received_rounded,
                      accentColor: AppColors.moduleMoney,
                      options: accounts
                          .map(
                            (acc) => AppSelectOption<int>(
                              value: acc.id,
                              label: acc.name,
                              subtitle: MoneyAccountType.label(acc.type),
                              trailingText: CurrencyUtils.format(acc.balance),
                              icon: Icons.account_balance_outlined,
                              tintColor: AppColors.moduleMoney,
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _toAccountId = val),
                    ),
                    AppSpacing.gapH12,
                    AppTextField(
                      key: const ValueKey('transfer_amount_input'),
                      controller: _amountController,
                      label: StringConstants.amountLabel,
                      showExternalLabel: true,
                      hint: '0.00',
                      prefixText: '${CurrencyUtils.symbol} ',
                      accentColor: AppColors.moduleMoney,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      validator: Validators.validateAmount,
                    ),
                    AppSpacing.gapH12,
                    AppTextField(
                      key: const ValueKey('transfer_note_input'),
                      controller: _noteController,
                      label: StringConstants.noteLabel,
                      showExternalLabel: true,
                      hint: StringConstants.noteHint,
                      accentColor: AppColors.moduleMoney,
                    ),
                    AppSpacing.gapH20,
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const ValueKey('transfer_submit_btn'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.moduleMoney,
                          foregroundColor: AppColors.textWhite,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                        ),
                        onPressed: () => _submitTransfer(context),
                        icon: const Icon(Icons.swap_horiz_rounded),
                        label: const AppText(StringConstants.transfer),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
