import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/automation/life_automation_engine.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/services/on_device_ocr_service.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_cross_link_chip.dart';
import '../../../../core/widgets/app_inset_group.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../di/injection_container.dart';
import '../../data/datasources/life_goals_service.dart';
import '../../data/datasources/merchant_rules_service.dart';
import '../../domain/entities/money_category.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/services/bank_sms_transaction_parser.dart';
import '../bloc/money_bloc.dart';
import 'amount_input_card.dart';
import 'category_grid_selector.dart';

/// Full-featured Add / Edit transaction bottom sheet (Expense ⇄ Income).
class AddTransactionSheet extends StatefulWidget {
  final TransactionEntity? existing;
  final String initialType;
  final MoneyCategory? initialCategory;

  const AddTransactionSheet({
    super.key,
    this.existing,
    this.initialType = 'expense',
    this.initialCategory,
  });

  static Future<void> show(
    BuildContext context, {
    TransactionEntity? existing,
    String initialType = 'expense',
    MoneyCategory? initialCategory,
  }) {
    final bloc = context.read<MoneyBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: AddTransactionSheet(
          existing: existing,
          initialType: initialType,
          initialCategory: initialCategory,
        ),
      ),
    );
  }

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  static const List<String> _paymentModes = ['UPI', 'Card', 'Cash', 'Bank'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _noteCtrl;

  late String _type; // 'expense' | 'income'
  late String _selectedCategoryKey;
  late String _selectedMode;
  late DateTime _selectedDate;
  int? _selectedAccountId;
  bool _isSubmitting = false;
  bool _isCategoryGrid = false;
  bool _aiAutoCategorized = false;

  bool get _isEditing => widget.existing != null;
  bool get _isIncome => _type == 'income';

  static MoneyCategory? _inferCategoryFromTitle(
    String rawTitle, {
    required bool isIncome,
  }) {
    final q = rawTitle.toLowerCase().trim();
    if (q.length < 3) return null;
    if (isIncome) {
      if (q.contains('salary') ||
          q.contains('paycheck') ||
          q.contains('stipend')) {
        return MoneyCategory.salary;
      }
      if (q.contains('freelance') ||
          q.contains('client') ||
          q.contains('invoice') ||
          q.contains('project')) {
        return MoneyCategory.business;
      }
      if (q.contains('dividend') ||
          q.contains('interest') ||
          q.contains('stock') ||
          q.contains('mutual')) {
        return MoneyCategory.investmentReturn;
      }
      if (q.contains('gift') ||
          q.contains('cashback') ||
          q.contains('refund')) {
        return MoneyCategory.gift;
      }
      return null;
    }

    if (q.contains('swiggy') ||
        q.contains('zomato') ||
        q.contains('coffee') ||
        q.contains('cafe') ||
        q.contains('dinner') ||
        q.contains('lunch') ||
        q.contains('breakfast') ||
        q.contains('grocery') ||
        q.contains('blinkit') ||
        q.contains('zepto') ||
        q.contains('restaurant')) {
      return MoneyCategory.food;
    }
    if (q.contains('uber') ||
        q.contains('ola') ||
        q.contains('rapido') ||
        q.contains('metro') ||
        q.contains('petrol') ||
        q.contains('fuel') ||
        q.contains('cab') ||
        q.contains('auto') ||
        q.contains('parking')) {
      return MoneyCategory.transport;
    }
    if (q.contains('amazon') ||
        q.contains('flipkart') ||
        q.contains('myntra') ||
        q.contains('clothes') ||
        q.contains('shoes') ||
        q.contains('headphone') ||
        q.contains('mall')) {
      return MoneyCategory.shopping;
    }
    if (q.contains('rent') ||
        q.contains('electric') ||
        q.contains('wifi') ||
        q.contains('broadband') ||
        q.contains('airtel') ||
        q.contains('jio') ||
        q.contains('water') ||
        q.contains('gas') ||
        q.contains('emi')) {
      return MoneyCategory.bills;
    }
    if (q.contains('netflix') ||
        q.contains('spotify') ||
        q.contains('movie') ||
        q.contains('pvr') ||
        q.contains('inox') ||
        q.contains('game') ||
        q.contains('youtube')) {
      return MoneyCategory.entertainment;
    }
    if (q.contains('pharmacy') ||
        q.contains('apollo') ||
        q.contains('doctor') ||
        q.contains('hospital') ||
        q.contains('medicine') ||
        q.contains('gym') ||
        q.contains('cult')) {
      return MoneyCategory.health;
    }
    if (q.contains('flight') ||
        q.contains('indigo') ||
        q.contains('hotel') ||
        q.contains('airbnb') ||
        q.contains('irctc') ||
        q.contains('train') ||
        q.contains('trip')) {
      return MoneyCategory.travel;
    }
    return null;
  }

  List<MoneyCategory> get _categories => _isIncome
      ? MoneyCategory.incomeCategories
      : MoneyCategory.expenseCategories;

  final BankSmsTransactionParser _smsParser = const BankSmsTransactionParser();
  Map<String, MerchantRuleMemory> _learnedRules = const {};
  bool _smsAutofilled = false;
  bool _isScanningReceipt = false;
  bool _showOptionalDetails = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadLearnedRules());
    final existing = widget.existing;
    if (existing != null) {
      _type = existing.type;
      _amountCtrl = TextEditingController(
        text: existing.amount.toStringAsFixed(2),
      );
      _titleCtrl = TextEditingController(text: existing.title);
      _noteCtrl = TextEditingController(text: existing.note ?? '');
      _selectedCategoryKey = existing.categoryInfo.key;
      _selectedMode = _paymentModes.contains(existing.mode)
          ? existing.mode
          : 'UPI';
      _selectedDate = existing.dateTime;
      _selectedAccountId = existing.accountId;
      _showOptionalDetails =
          existing.accountId != null ||
          (existing.note?.trim().isNotEmpty ?? false);
    } else {
      _type = widget.initialCategory?.isIncome == true
          ? 'income'
          : widget.initialType;
      _amountCtrl = TextEditingController();
      _titleCtrl = TextEditingController();
      _noteCtrl = TextEditingController();
      _selectedCategoryKey = widget.initialCategory?.key ?? '';
      _selectedMode = 'UPI';
      _selectedDate = DateTime.now();
      _selectedAccountId = null;
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLearnedRules() async {
    if (!sl.isRegistered<MerchantRulesService>()) return;
    try {
      final rules = await sl<MerchantRulesService>().loadRules();
      if (mounted) _learnedRules = rules;
    } catch (_) {}
  }

  Future<void> _pasteFromBankSms() async {
    final clip = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = clip?.text?.trim() ?? '';
    if (!mounted) return;
    if (raw.isEmpty) {
      SnackbarUtils.showInfo(
        context,
        'Copy a bank or UPI alert first, then tap Paste Bank SMS.',
      );
      return;
    }
    final parsed = _smsParser.parse(raw, learnedRules: _learnedRules);
    if (parsed == null) {
      SnackbarUtils.showInfo(
        context,
        'Clipboard text did not look like a bank or UPI debit/credit alert.',
      );
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _type = parsed.isIncome ? 'income' : 'expense';
      _amountCtrl.text = parsed.amount.toStringAsFixed(
        parsed.amount == parsed.amount.roundToDouble() ? 0 : 2,
      );
      _titleCtrl.text = parsed.merchantTitle;
      _selectedCategoryKey = parsed.categoryKey;
      _selectedMode = _paymentModes.contains(parsed.paymentMode)
          ? parsed.paymentMode
          : 'UPI';
      if (parsed.parsedDate != null) {
        _selectedDate = parsed.parsedDate!;
      }
      _aiAutoCategorized = true;
      _smsAutofilled = true;
    });
    SnackbarUtils.showSuccess(
      context,
      parsed.matchedLearnedRule
          ? 'Filled from SMS using your saved rule for ${parsed.merchantTitle}'
          : 'Filled from bank / UPI SMS: ${parsed.merchantTitle}',
    );
  }

  Future<void> _scanReceiptOcr() async {
    if (_isScanningReceipt) return;
    final ocr = sl.isRegistered<OnDeviceOcrService>()
        ? sl<OnDeviceOcrService>()
        : OnDeviceOcrService();
    final cap = ocr.checkAvailability();
    if (!cap.canAttemptHardware) {
      SnackbarUtils.showInfo(context, cap.userMessage);
      return;
    }
    setState(() => _isScanningReceipt = true);
    try {
      final result = await ocr.scanReceipt(fromCamera: true);
      if (!mounted) return;
      if (result == null) return;
      if (result.usedFallback ||
          (result.detectedAmount == null && result.detectedVendor == null)) {
        SnackbarUtils.showInfo(
          context,
          'Could not read receipt text clearly. Try better lighting or enter details manually.',
        );
        return;
      }
      unawaited(HapticFeedback.selectionClick());
      setState(() {
        _type = 'expense';
        if (result.detectedAmount != null && result.detectedAmount! > 0) {
          _amountCtrl.text = result.detectedAmount!.toStringAsFixed(
            result.detectedAmount == result.detectedAmount!.roundToDouble()
                ? 0
                : 2,
          );
        }
        if (result.detectedVendor != null &&
            result.detectedVendor!.isNotEmpty) {
          _titleCtrl.text = result.detectedVendor!;
          final inferred = _inferCategoryFromTitle(
            result.detectedVendor!,
            isIncome: false,
          );
          if (inferred != null) {
            _selectedCategoryKey = inferred.key;
            _aiAutoCategorized = true;
          }
        }
        if (result.detectedDateIso != null) {
          final parsedDate = DateTime.tryParse(result.detectedDateIso!);
          if (parsedDate != null) _selectedDate = parsedDate;
        }
      });
      SnackbarUtils.showSuccess(
        context,
        'Receipt scanned offline on this device',
      );
    } finally {
      if (mounted) setState(() => _isScanningReceipt = false);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _amountCtrl.clear();
      _titleCtrl.clear();
      _noteCtrl.clear();
      _selectedCategoryKey = '';
      _selectedMode = 'UPI';
      _selectedDate = DateTime.now();
    });
  }

  void _repeatToday() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.parse(_amountCtrl.text.trim());
    final title = _titleCtrl.text.trim();
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();
    final cat = MoneyCategory.resolve(
      _selectedCategoryKey,
      isIncome: _isIncome,
    );
    context.read<MoneyBloc>().add(
      AddTransaction(
        title: title,
        category: cat.key,
        amount: amount,
        mode: _selectedMode,
        iconCodePoint: cat.icon.codePoint,
        type: _type,
        date: DateTime.now(),
        note: note,
      ),
    );
    Navigator.of(context).pop();
    SnackbarUtils.showSuccess(
      context,
      '${StringConstants.repeatedTodayMessage}: $title',
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(now) ? now : _selectedDate,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedCategoryKey.isEmpty) {
      SnackbarUtils.showError(context, StringConstants.selectCategoryError);
      return;
    }

    setState(() => _isSubmitting = true);
    final amount = double.parse(_amountCtrl.text.trim());
    final title = _titleCtrl.text.trim();
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();
    final cat = MoneyCategory.resolve(
      _selectedCategoryKey,
      isIncome: _isIncome,
    );
    final bloc = context.read<MoneyBloc>();

    if (sl.isRegistered<MerchantRulesService>()) {
      unawaited(
        sl<MerchantRulesService>().learnRule(
          displayTitle: title,
          categoryKey: cat.key,
          defaultMode: _selectedMode,
        ),
      );
    }

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        title: title,
        category: cat.key,
        amount: amount,
        mode: _selectedMode,
        iconCodePoint: cat.icon.codePoint,
        date: _selectedDate.toIso8601String(),
        type: _type,
        note: note,
        accountId: _selectedAccountId,
        clearAccountId: _selectedAccountId == null,
      );
      bloc.add(UpdateTransaction(updated));
      if (!mounted) return;
      Navigator.of(context).pop();
      SnackbarUtils.showSuccess(context, StringConstants.transactionUpdated);
      return;
    }

    bloc.add(
      AddTransaction(
        title: title,
        category: cat.key,
        amount: amount,
        mode: _selectedMode,
        iconCodePoint: cat.icon.codePoint,
        type: _type,
        date: _selectedDate,
        note: note,
        accountId: _selectedAccountId,
      ),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    final addMore = await _showAddedDialog(
      title: title,
      amount: amount,
      category: cat,
    );
    if (!mounted) return;
    if (addMore == true) {
      _resetForm();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _saveOneYearWarrantyToVault(String title, double amount) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('vault_custom_documents_v1');
    final list = raw != null && raw.isNotEmpty
        ? (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>()
        : <Map<String, dynamic>>[];
    final expiryDate = DateTime(
      _selectedDate.year + 1,
      _selectedDate.month,
      _selectedDate.day,
    );
    list.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch & 0x7FFFFFFF,
      'title': '$title (${CurrencyUtils.format(amount, decimals: 0)}) Warranty',
      'category': 'Warranties',
      'expiry': DateFormat('dd MMM yyyy').format(expiryDate),
      'isExpiringSoon': false,
      'hasReminder': true,
      'iconCodePoint': Icons.verified_user_outlined.codePoint,
    });
    await prefs.setString('vault_custom_documents_v1', jsonEncode(list));
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.vault,
      }, origin: 'money_warranty_bridge');
    }
  }

  Future<bool?> _showAddedDialog({
    required String title,
    required double amount,
    required MoneyCategory category,
  }) async {
    var warrantySaved = false;
    var roundUpSwept = false;
    final roundUpDelta = !_isIncome
        ? LifeAutomationEngine.computeRoundUpDelta(amount, unit: 100)
        : 0.0;
    final roundUpPocket =
        (roundUpDelta > 0 && sl.isRegistered<LifeGoalsService>())
        ? await sl<LifeGoalsService>().activeRoundUpPocket()
        : null;
    if (!mounted) return false;
    return showDialog<bool>(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            final palette = dialogCtx.palette;
            final text = dialogCtx.text;
            return AlertDialog(
              backgroundColor: palette.card,
              shape: const RoundedRectangleBorder(
                borderRadius: AppRadius.radiusXl,
              ),
              contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.moduleMoney.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.moduleMoney,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 14),
                  AppText(
                    _isIncome
                        ? StringConstants.incomeAdded
                        : StringConstants.expenseAdded,
                    style: text.headlineSmall?.copyWith(color: palette.heading),
                  ),
                  const SizedBox(height: 6),
                  AppText(
                    '${CurrencyUtils.format(amount, decimals: 2)} in ${category.label} has been logged.',
                    textAlign: TextAlign.center,
                    style: text.bodySmall?.copyWith(color: palette.body),
                  ),
                  if (!_isIncome &&
                      roundUpPocket != null &&
                      roundUpDelta > 0) ...[
                    const SizedBox(height: 10),
                    if (roundUpSwept)
                      AppText.captionBold(
                        'Swept ${CurrencyUtils.format(roundUpDelta, decimals: 0)} into ${roundUpPocket.title}',
                        color: AppColors.moduleMoney,
                      )
                    else
                      AppCrossLinkChip(
                        key: const ValueKey('sweep_round_up_pocket_chip'),
                        icon: Icons.savings_outlined,
                        label:
                            'Sweep ${CurrencyUtils.format(roundUpDelta, decimals: 0)} spare change to ${roundUpPocket.title}',
                        accentColor: AppColors.moduleMoney,
                        emphasized: true,
                        onTap: () async {
                          await sl<LifeGoalsService>().topUpGoal(
                            roundUpPocket.id,
                            roundUpDelta,
                          );
                          setDialogState(() => roundUpSwept = true);
                        },
                      ),
                  ],
                  if (!_isIncome) ...[
                    const SizedBox(height: 12),
                    if (warrantySaved)
                      const AppText.captionBold(
                        '1-year warranty saved in Vault Locker',
                        color: AppColors.moduleVault,
                      )
                    else
                      AppCrossLinkChip(
                        key: const ValueKey('save_warranty_from_expense_chip'),
                        icon: Icons.verified_user_outlined,
                        label: 'Save 1-year warranty in Vault',
                        accentColor: AppColors.moduleVault,
                        emphasized: true,
                        onTap: () async {
                          await _saveOneYearWarrantyToVault(title, amount);
                          setDialogState(() => warrantySaved = true);
                        },
                      ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(true),
                          child: const AppText(StringConstants.addAnother),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => Navigator.of(dialogCtx).pop(false),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.moduleMoney,
                            foregroundColor: AppColors.textWhite,
                          ),
                          child: const AppText(StringConstants.done),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final isDark = palette.isDark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final accent = _isIncome ? AppColors.success : AppColors.moduleMoney;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: palette.scaffold,
        borderRadius: AppRadius.topXxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            decoration: BoxDecoration(
              color: palette.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppText(
                        _isEditing
                            ? StringConstants.editTransaction
                            : (_isIncome
                                  ? StringConstants.addIncome
                                  : StringConstants.addExpense),
                        style: text.titleLarge?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                          color: palette.heading,
                        ),
                      ),
                      const SizedBox(height: 2),
                      AppText(
                        _isEditing
                            ? 'Update transaction details'
                            : (_isIncome
                                  ? 'Log incoming money or salary'
                                  : 'Track where your money went'),
                        style: text.labelMedium?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: palette.caption,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isEditing) ...[
                  TextButton.icon(
                    key: const ValueKey('repeat_today_tx_btn'),
                    onPressed: _repeatToday,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(Icons.copy_rounded, size: 14, color: accent),
                    label: AppText(
                      StringConstants.repeatTodayLabel,
                      style: text.labelMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ] else ...[
                  TextButton(
                    onPressed: _resetForm,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: AppText(
                      'Clear',
                      style: text.labelMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.caption,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: palette.surfaceMuted,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: isDark ? palette.body : palette.heading,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_isEditing) ...[
                      Row(
                        children: [
                          Expanded(
                            child: _buildQuickFillButton(
                              key: const ValueKey('paste_bank_sms_chip'),
                              icon: Icons.sms_outlined,
                              label: _smsAutofilled
                                  ? 'Filled from SMS'
                                  : 'Paste Bank / UPI SMS',
                              accent: AppColors.primary,
                              emphasized: _smsAutofilled,
                              onTap: _pasteFromBankSms,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildQuickFillButton(
                              key: const ValueKey('scan_receipt_ocr_chip'),
                              icon: Icons.document_scanner_outlined,
                              label: _isScanningReceipt
                                  ? 'Scanning...'
                                  : 'Scan Receipt',
                              accent: AppColors.moduleMoney,
                              emphasized: false,
                              onTap: _scanReceiptOcr,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    // Expense / Income Segmented Switcher
                    Container(
                      height: 44,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: isDark ? palette.card : palette.surfaceMuted,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: palette.divider, width: 0.8),
                      ),
                      child: Row(
                        children: [
                          _buildTypeSegment(
                            icon: Icons.arrow_outward_rounded,
                            label: StringConstants.expense,
                            selected: !_isIncome,
                            color: AppColors.moduleMoney,
                            onTap: () => setState(() {
                              _type = 'expense';
                              if (MoneyCategory.resolve(
                                _selectedCategoryKey,
                              ).isIncome) {
                                _selectedCategoryKey = '';
                              }
                            }),
                          ),
                          _buildTypeSegment(
                            icon: Icons.south_west_rounded,
                            label: StringConstants.income,
                            selected: _isIncome,
                            color: AppColors.success,
                            onTap: () => setState(() {
                              _type = 'income';
                              if (!MoneyCategory.resolve(
                                _selectedCategoryKey,
                                isIncome: true,
                              ).isIncome) {
                                _selectedCategoryKey = MoneyCategory.salary.key;
                              }
                            }),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Amount input card
                    AmountInputCard(
                      controller: _amountCtrl,
                      accentColor: accent,
                    ),
                    const SizedBox(height: 16),

                    // Category header with view toggle (Strip ⇄ Grid) & active selection tag
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppText(
                              StringConstants.categoryLabel,
                              style: text.labelLarge?.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.1,
                                color: palette.body,
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => setState(
                                () => _isCategoryGrid = !_isCategoryGrid,
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: palette.surfaceMuted,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _isCategoryGrid
                                          ? Icons.view_carousel_rounded
                                          : Icons.grid_view_rounded,
                                      size: 13,
                                      color: palette.caption,
                                    ),
                                    const SizedBox(width: 4),
                                    AppText(
                                      _isCategoryGrid ? 'Strip' : 'Grid',
                                      style: text.labelSmall?.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: palette.caption,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_selectedCategoryKey.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(
                                alpha: isDark ? 0.22 : 0.12,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: AppText(
                              MoneyCategory.resolve(
                                _selectedCategoryKey,
                                isIncome: _isIncome,
                              ).label,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: accent,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Category Selector (Fluid horizontal strip by default, expandable to 4-column grid)
                    CategoryGridSelector(
                      categories: _categories,
                      selectedKey: _selectedCategoryKey,
                      isGrid: _isCategoryGrid,
                      onSelect: (c) => setState(() {
                        _selectedCategoryKey = c.key;
                        _aiAutoCategorized = false;
                      }),
                    ),
                    const SizedBox(height: 18),

                    // Details Section Header
                    const AppFieldLabel(
                      StringConstants.detailsLabel,
                      padding: EdgeInsets.only(bottom: 10),
                    ),

                    // Details card: Merchant, Date & Mode row
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.card,
                        borderRadius: AppRadius.radiusLg,
                        border: Border.all(color: palette.divider),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Merchant / Payee (with AI smart auto-categorization)
                          AppTextField(
                            controller: _titleCtrl,
                            label: _isIncome
                                ? StringConstants.incomeSourceLabel
                                : StringConstants.merchantLabel,
                            hint: _isIncome
                                ? StringConstants.incomeSourceHint
                                : StringConstants.merchantHint,
                            accentColor: accent,
                            prefixIcon: const Icon(
                              Icons.storefront_rounded,
                              size: 19,
                            ),
                            onChanged: (val) {
                              final inferred = _inferCategoryFromTitle(
                                val,
                                isIncome: _isIncome,
                              );
                              if (inferred != null &&
                                  (_selectedCategoryKey.isEmpty ||
                                      _aiAutoCategorized)) {
                                setState(() {
                                  _selectedCategoryKey = inferred.key;
                                  _aiAutoCategorized = true;
                                });
                              }
                            },
                            validator: (v) => Validators.validateRequired(
                              v,
                              _isIncome
                                  ? StringConstants.incomeSourceLabel
                                  : StringConstants.merchantLabel,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Date & Payment mode side-by-side row
                          Row(
                            children: [
                              // Date Picker Pill
                              Expanded(
                                flex: 5,
                                child: InkWell(
                                  onTap: _pickDate,
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: palette.surfaceMuted,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: palette.divider,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_rounded,
                                          size: 16,
                                          color: accent,
                                        ),
                                        const SizedBox(width: 7),
                                        Expanded(
                                          child: AppText(
                                            AppDateUtils.formatDate(
                                              _selectedDate,
                                            ),
                                            style: text.labelLarge?.copyWith(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w600,
                                              color: palette.heading,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),

                              // Payment Mode Pill Selector
                              Expanded(
                                flex: 6,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: palette.surfaceMuted,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: palette.divider),
                                  ),
                                  child: Row(
                                    children: _paymentModes.map((m) {
                                      final isSelected = _selectedMode == m;
                                      return Expanded(
                                        child: GestureDetector(
                                          onTap: () =>
                                              setState(() => _selectedMode = m),
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                              milliseconds: 140,
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isSelected
                                                  ? accent
                                                  : AppColors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              boxShadow: isSelected && !isDark
                                                  ? [
                                                      BoxShadow(
                                                        color: accent
                                                            .withValues(
                                                              alpha: 0.25,
                                                            ),
                                                        blurRadius: 4,
                                                        offset: const Offset(
                                                          0,
                                                          1,
                                                        ),
                                                      ),
                                                    ]
                                                  : null,
                                            ),
                                            alignment: Alignment.center,
                                            child: AppText(
                                              m,
                                              style: text.labelSmall?.copyWith(
                                                fontSize: 11,
                                                fontWeight: isSelected
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                color: isSelected
                                                    ? AppColors.textWhite
                                                    : (isDark
                                                          ? palette.caption
                                                          : palette.body),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Progressive Disclosure: Optional Account & Note
                    AppInsetGroup(
                      children: [
                        AppInsetRow(
                          key: const ValueKey('tx_optional_details_toggle'),
                          icon: Icons.tune_rounded,
                          iconColor: accent,
                          title: 'Account & note',
                          subtitle: _noteCtrl.text.trim().isNotEmpty
                              ? 'Note added'
                              : (_selectedAccountId != null
                                    ? 'Linked to account'
                                    : 'Optional ledger link & memo'),
                          onTap: () => setState(
                            () => _showOptionalDetails = !_showOptionalDetails,
                          ),
                          trailing: Icon(
                            _showOptionalDetails
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 20,
                            color: palette.caption,
                          ),
                        ),
                        if (_showOptionalDetails)
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                BlocBuilder<MoneyBloc, MoneyState>(
                                  buildWhen: (prev, curr) =>
                                      prev.runtimeType != curr.runtimeType ||
                                      (prev is MoneyLoaded &&
                                          curr is MoneyLoaded &&
                                          prev.accounts != curr.accounts),
                                  builder: (context, moneyState) {
                                    if (moneyState is! MoneyLoaded ||
                                        moneyState.accounts.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const AppFieldLabel(
                                            'Account',
                                            padding: EdgeInsets.only(bottom: 6),
                                          ),
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Row(
                                              children: moneyState.accounts.map((
                                                acc,
                                              ) {
                                                final selected =
                                                    _selectedAccountId ==
                                                    acc.id;
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        right: 6,
                                                      ),
                                                  child: ChoiceChip(
                                                    selected: selected,
                                                    onSelected: (val) => setState(
                                                      () => _selectedAccountId =
                                                          val ? acc.id : null,
                                                    ),
                                                    visualDensity:
                                                        VisualDensity.compact,
                                                    label: AppText(
                                                      acc.name,
                                                      style: text.labelSmall
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color: selected
                                                                ? accent
                                                                : palette.body,
                                                          ),
                                                    ),
                                                  ),
                                                );
                                              }).toList(),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                AppTextField(
                                  controller: _noteCtrl,
                                  label: StringConstants.noteLabel,
                                  hint: StringConstants.noteHint,
                                  showExternalLabel: true,
                                  maxLines: 2,
                                  accentColor: accent,
                                  prefixIcon: const Icon(
                                    Icons.notes_rounded,
                                    size: 19,
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Primary Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: AppColors.textWhite,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: _isSubmitting ? null : _submit,
                        icon: _isSubmitting
                            ? const SizedBox.shrink()
                            : const Icon(Icons.check_rounded, size: 20),
                        label: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: AppColors.textWhite,
                                  ),
                                )
                              : AppText(
                                  _isEditing
                                      ? StringConstants.save
                                      : (_isIncome
                                            ? StringConstants.addIncome
                                            : StringConstants.addExpense),
                                  style: text.labelLarge?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textWhite,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFillButton({
    Key? key,
    required IconData icon,
    required String label,
    required Color accent,
    required bool emphasized,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    return Material(
      key: key,
      color: accent.withValues(
        alpha: emphasized
            ? (palette.isDark ? 0.24 : 0.14)
            : (palette.isDark ? 0.14 : 0.08),
      ),
      borderRadius: AppRadius.radiusMd,
      child: InkWell(
        borderRadius: AppRadius.radiusMd,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.radiusMd,
            border: Border.all(
              color: accent.withValues(
                alpha: emphasized ? 0.50 : (palette.isDark ? 0.26 : 0.18),
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Flexible(
                child: AppText.labelSmall(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeSegment({
    required IconData icon,
    required String label,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    final text = context.text;
    final isDark = palette.isDark;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? color : AppColors.transparent,
            borderRadius: BorderRadius.circular(9),
            boxShadow: selected && !isDark
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected ? AppColors.textWhite : palette.caption,
              ),
              const SizedBox(width: 6),
              AppText(
                label,
                style: text.labelLarge?.copyWith(
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: selected ? AppColors.textWhite : palette.body,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
