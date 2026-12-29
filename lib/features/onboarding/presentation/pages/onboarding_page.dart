import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_seeder.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../../../money/domain/usecases/manage_budgets_and_accounts_usecase.dart';
import '../../../money/domain/usecases/manage_transactions_usecase.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../data/onboarding_preferences.dart';

/// Four-step first-run onboarding flow:
/// 1. Name & avatar swatch
/// 2. Currency & monthly safe-spend budget
/// 3. Optional Vault protection info
/// 4. Start clean vs. explore with sample data
class OnboardingPage extends StatefulWidget {
  final bool isReplay;

  const OnboardingPage({super.key, this.isReplay = false});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const int _totalSteps = 4;
  static const List<String> _currencies = [
    'INR',
    'USD',
    'EUR',
    'GBP',
    'AED',
    'JPY',
  ];
  static const List<Color> _avatarColors = [
    AppColors.primary,
    AppColors.secondary,
    AppColors.focusPomodoro,
    AppColors.moduleMoney,
  ];
  static const List<String> _avatarNames = [
    'Indigo',
    'Teal',
    'Amber',
    'Emerald',
  ];

  final PageController _pageController = PageController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _taglineCtrl = TextEditingController();
  final TextEditingController _budgetCtrl = TextEditingController(
    text: '40000',
  );
  final TextEditingController _fixedBillsCtrl = TextEditingController(
    text: '8000',
  );

  int _step = 0;
  int _avatarIndex = 0;
  String _currency = 'INR';
  String _startMode = 'clean'; // 'clean' | 'sample'
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (sl.isRegistered<ProfileBloc>()) {
      final profile = sl<ProfileBloc>().state.profile;
      _currency = _currencies.contains(profile.currencyCode)
          ? profile.currencyCode
          : 'INR';
      _avatarIndex = profile.avatarPresetIndex.clamp(
        0,
        _avatarColors.length - 1,
      );
      if (widget.isReplay) {
        _nameCtrl.text = profile.displayName;
        _taglineCtrl.text = profile.tagline;
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameCtrl.dispose();
    _taglineCtrl.dispose();
    _budgetCtrl.dispose();
    _fixedBillsCtrl.dispose();
    super.dispose();
  }

  double get _monthlyBudget =>
      double.tryParse(_budgetCtrl.text.replaceAll(',', '').trim()) ?? 0;

  double get _fixedBills =>
      double.tryParse(_fixedBillsCtrl.text.replaceAll(',', '').trim()) ?? 0;

  double get _estimatedDailySafe {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final pool = (_monthlyBudget - _fixedBills).clamp(0.0, double.infinity);
    return pool / daysInMonth;
  }

  void _goToStep(int index) {
    final clamped = index.clamp(0, _totalSteps - 1);
    setState(() => _step = clamped);
    _pageController.animateToPage(
      clamped,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish({String? overrideMode}) async {
    if (_saving) return;
    setState(() => _saving = true);

    final mode = overrideMode ?? _startMode;
    final name = _nameCtrl.text.trim();
    final tagline = _taglineCtrl.text.trim();

    try {
      if (sl.isRegistered<ProfileBloc>()) {
        final profileBloc = sl<ProfileBloc>();
        profileBloc
          ..add(
            UpdateProfileIdentity(
              displayName: name.isEmpty ? 'You' : name,
              tagline: tagline.isEmpty ? 'Daily Life OS' : tagline,
            ),
          )
          ..add(SelectAvatarPreset(_avatarIndex))
          ..add(ChangeCurrencyPreference(_currency));
      }
      CurrencyUtils.setCurrency(_currency);

      if (sl.isRegistered<AppDatabase>()) {
        final db = sl<AppDatabase>();
        if (mode == 'sample') {
          await DatabaseSeeder.seedIfEmpty(db);
        }
      }

      if (sl.isRegistered<UpdateBudgetUseCase>()) {
        await sl<UpdateBudgetUseCase>()(_monthlyBudget, _fixedBills);
      }
      if (sl.isRegistered<UpdateMoneySettingsUseCase>()) {
        await sl<UpdateMoneySettingsUseCase>()(currencyCode: _currency);
      }

      await OnboardingPreferences.markCompleted(startMode: mode);
      if (sl.isRegistered<WorkspaceSyncBus>()) {
        sl<WorkspaceSyncBus>().notifyAll(origin: 'onboarding');
      }

      if (!mounted) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      SnackbarUtils.showError(
        context,
        'Could not finish setup. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Scaffold(
      backgroundColor: palette.scaffold,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Row(
                          children: List.generate(_totalSteps, (idx) {
                            final active = idx <= _step;
                            return Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 220),
                                height: 4,
                                margin: EdgeInsets.only(
                                  right: idx == _totalSteps - 1 ? 0 : 6,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : palette.border,
                                  borderRadius: AppRadius.radiusXs,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      TextButton(
                        key: const Key('onboarding_skip_button'),
                        onPressed: _saving
                            ? null
                            : () => _finish(overrideMode: 'clean'),
                        child: AppText(
                          'Skip',
                          style: text.labelLarge?.copyWith(
                            color: palette.caption,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildIdentityStep(context),
                      _buildCurrencyBudgetStep(context),
                      _buildPrivacyStep(context),
                      _buildStartModeStep(context),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: palette.card,
                    border: Border(top: BorderSide(color: palette.border)),
                  ),
                  child: Row(
                    children: [
                      if (_step > 0)
                        OutlinedButton(
                          onPressed: _saving
                              ? null
                              : () => _goToStep(_step - 1),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            side: BorderSide(color: palette.border),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                          ),
                          child: AppText(
                            'Back',
                            style: text.labelLarge?.copyWith(
                              color: palette.body,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      if (_step > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: FilledButton(
                          key: const Key('onboarding_primary_button'),
                          onPressed: _saving
                              ? null
                              : _step < _totalSteps - 1
                              ? () => _goToStep(_step + 1)
                              : _finish,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: const RoundedRectangleBorder(
                              borderRadius: AppRadius.radiusMd,
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : AppText(
                                  _step < _totalSteps - 1
                                      ? 'Continue'
                                      : _startMode == 'clean'
                                      ? 'Start clean'
                                      : 'Start with sample data',
                                  style: text.labelLarge?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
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
  }

  Widget _stepHeader(BuildContext context, int step, String title, String sub) {
    final palette = context.palette;
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Step $step of $_totalSteps',
          style: text.labelMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        AppText(
          title,
          style: text.headlineMedium?.copyWith(
            color: palette.heading,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        AppText(
          sub,
          style: text.bodyMedium?.copyWith(color: palette.caption, height: 1.4),
        ),
      ],
    );
  }

  Widget _buildIdentityStep(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final display = _nameCtrl.text.trim();
    final monogram = display.isEmpty ? 'Y' : display[0].toUpperCase();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(
            context,
            1,
            'What should we call you?',
            'Your name appears on Today and spoken briefings. Everything stays on this device.',
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: _avatarColors[_avatarIndex],
                borderRadius: AppRadius.radiusLg,
              ),
              alignment: Alignment.center,
              child: AppText(
                monogram,
                style: text.headlineLarge?.copyWith(
                  color: AppColors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            key: const Key('onboarding_name_input'),
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Your name',
              hintText: 'For example, Mahesh',
              filled: true,
              fillColor: palette.card,
              border: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(color: palette.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _taglineCtrl,
            decoration: InputDecoration(
              labelText: 'Focus or role (optional)',
              hintText: 'Product designer, student, builder...',
              filled: true,
              fillColor: palette.card,
              border: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(color: palette.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppText(
            'Badge color',
            style: text.labelLarge?.copyWith(
              color: palette.heading,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Column(
            children: [
              for (var row = 0; row < _avatarColors.length; row += 2) ...[
                if (row > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    for (var col = 0; col < 2; col++) ...[
                      if (col > 0) const SizedBox(width: 10),
                      Expanded(
                        child: row + col < _avatarColors.length
                            ? _buildBadgeColorOption(context, row + col)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadgeColorOption(BuildContext context, int index) {
    final palette = context.palette;
    final text = context.text;
    final selected = index == _avatarIndex;
    final swatch = _avatarColors[index];

    return Material(
      color: selected
          ? swatch.withValues(alpha: palette.isDark ? 0.18 : 0.10)
          : palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusMd,
        side: BorderSide(
          color: selected ? swatch : palette.border,
          width: selected ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _avatarIndex = index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppText(
                  _avatarNames[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium?.copyWith(
                    color: selected ? palette.heading : palette.body,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, size: 16, color: swatch),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrencyBudgetStep(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final prevCurrency = CurrencyUtils.current.code;
    CurrencyUtils.setCurrency(_currency);
    final safeText = CurrencyUtils.format(_estimatedDailySafe, decimals: 0);
    CurrencyUtils.setCurrency(prevCurrency);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(
            context,
            2,
            'Set your currency and budget',
            'We use these numbers to show a realistic daily spending allowance on Today.',
          ),
          const SizedBox(height: AppSpacing.lg),
          AppText(
            'Currency',
            style: text.labelLarge?.copyWith(
              color: palette.heading,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Column(
            children: [
              for (var row = 0; row < _currencies.length; row += 3) ...[
                if (row > 0) const SizedBox(height: 8),
                Row(
                  children: [
                    for (var col = 0; col < 3; col++) ...[
                      if (col > 0) const SizedBox(width: 8),
                      Expanded(
                        child: row + col < _currencies.length
                            ? _buildCurrencyOption(
                                context,
                                _currencies[row + col],
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          TextField(
            key: const Key('onboarding_budget_input'),
            controller: _budgetCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Monthly spending budget ($_currency)',
              filled: true,
              fillColor: palette.card,
              border: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(color: palette.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _fixedBillsCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Fixed bills & rent ($_currency)',
              filled: true,
              fillColor: palette.card,
              border: OutlineInputBorder(
                borderRadius: AppRadius.radiusMd,
                borderSide: BorderSide(color: palette.border),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: AppRadius.radiusMd,
              border: Border.all(color: palette.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText(
                  'Estimated daily safe spend',
                  style: text.labelMedium?.copyWith(color: palette.caption),
                ),
                const SizedBox(height: 4),
                AppText(
                  safeText,
                  style: text.headlineMedium?.copyWith(
                    color: AppColors.moduleMoney,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyOption(BuildContext context, String code) {
    final palette = context.palette;
    final text = context.text;
    final selected = code == _currency;

    return Material(
      color: selected
          ? AppColors.primary.withValues(alpha: palette.isDark ? 0.20 : 0.10)
          : palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.radiusMd,
        side: BorderSide(
          color: selected ? AppColors.primary : palette.border,
          width: selected ? 1.5 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _currency = code),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
          child: Center(
            child: AppText(
              code,
              style: text.labelMedium?.copyWith(
                color: selected ? AppColors.primary : palette.body,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyStep(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final items = [
      (
        Icons.lock_outline_rounded,
        'Encrypted Vault storage',
        'Passwords and documents are encrypted with AES-256-GCM before saving to SQLite.',
      ),
      (
        Icons.fingerprint_rounded,
        'PIN, pattern, or biometrics',
        'Enable app lock inside the Vault or Money tab whenever you are ready.',
      ),
      (
        Icons.wifi_off_rounded,
        'Private by default',
        'No cloud account or external tracking. Optional Wi-Fi sync connects only to your own server.',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(
            context,
            3,
            'Your data stays yours',
            'You can configure biometric lock, decoy PIN, or JSON backups anytime from Profile and Vault.',
          ),
          const SizedBox(height: AppSpacing.lg),
          ...items.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: AppRadius.radiusMd,
                border: Border.all(color: palette.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.moduleVault.withValues(alpha: 0.12),
                      borderRadius: AppRadius.radiusSm,
                    ),
                    child: Icon(
                      item.$1,
                      color: AppColors.moduleVault,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          item.$2,
                          style: text.titleSmall?.copyWith(
                            color: palette.heading,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        AppText(
                          item.$3,
                          style: text.bodySmall?.copyWith(
                            color: palette.caption,
                            height: 1.4,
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
  }

  Widget _buildStartModeStep(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _stepHeader(
            context,
            4,
            'How would you like to start?',
            'Choose an empty workspace or load sample habits, notes, and spending to try things out.',
          ),
          const SizedBox(height: AppSpacing.lg),
          RadioGroup<String>(
            groupValue: _startMode,
            onChanged: (v) {
              if (v != null) setState(() => _startMode = v);
            },
            child: Column(
              children: [
                _modeCard(
                  context,
                  value: 'clean',
                  icon: Icons.check_circle_outline_rounded,
                  title: 'Start clean',
                  subtitle:
                      'Begin with zero demo entries. Best for tracking your real day from minute one.',
                ),
                const SizedBox(height: AppSpacing.sm),
                _modeCard(
                  context,
                  value: 'sample',
                  icon: Icons.explore_outlined,
                  title: 'Explore with sample data',
                  subtitle:
                      'Loads sample habits, tasks, notes, and transactions. You can wipe them anytime in Profile.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeCard(
    BuildContext context, {
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final palette = context.palette;
    final text = context.text;
    final selected = _startMode == value;

    return InkWell(
      key: Key('onboarding_mode_$value'),
      onTap: () => setState(() => _startMode = value),
      borderRadius: AppRadius.radiusMd,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: AppRadius.radiusMd,
          border: Border.all(
            color: selected ? AppColors.primary : palette.border,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : palette.caption,
              size: 24,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppText(
                    title,
                    style: text.titleSmall?.copyWith(
                      color: palette.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  AppText(
                    subtitle,
                    style: text.bodySmall?.copyWith(
                      color: palette.caption,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(value: value, activeColor: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
