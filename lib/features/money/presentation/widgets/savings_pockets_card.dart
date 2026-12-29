import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/horizontal_fade_strip.dart';
import '../../../../di/injection_container.dart';
import '../../data/datasources/life_goals_service.dart';
import '../../domain/entities/life_goal_entity.dart';

/// Horizontal Savings Pockets & Life Goals strip for Money Overview.
///
/// Uses zero-blur custom-painted progress rings wrapped in [RepaintBoundary]
/// to stay at 60-120fps during scroll.
class SavingsPocketsCard extends StatefulWidget {
  final VoidCallback? onGoalsChanged;

  const SavingsPocketsCard({super.key, this.onGoalsChanged});

  @override
  State<SavingsPocketsCard> createState() => _SavingsPocketsCardState();
}

class _SavingsPocketsCardState extends State<SavingsPocketsCard> {
  List<LifeGoalEntity> _goals = const [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (!sl.isRegistered<LifeGoalsService>()) {
      if (mounted) setState(() => _loaded = true);
      return;
    }
    try {
      final list = await sl<LifeGoalsService>().loadGoals();
      if (mounted) {
        setState(() {
          _goals = list;
          _loaded = true;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loaded = true);
    }
  }

  Future<void> _openTopUpDialog(LifeGoalEntity goal) async {
    final amountCtrl = TextEditingController(text: '2000');
    final delta = await showDialog<double>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          backgroundColor: p.card,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
          title: AppText('Top up ${goal.title}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.bodySmall(
                'Currently saved: ${CurrencyUtils.format(goal.savedAmount, decimals: 0)} of ${CurrencyUtils.format(goal.targetAmount, decimals: 0)}',
                color: p.secondary,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Amount to add',
                  prefixText: '${CurrencyUtils.symbol} ',
                  filled: true,
                  fillColor: p.surfaceMuted,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.radiusSm,
                    borderSide: BorderSide(color: p.border),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const AppText('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: goal.accentColor,
                foregroundColor: AppColors.textWhite,
              ),
              onPressed: () {
                final val = double.tryParse(amountCtrl.text.trim());
                if (val != null && val > 0) {
                  Navigator.of(ctx).pop(val);
                }
              },
              child: const AppText('Add savings'),
            ),
          ],
        );
      },
    );
    amountCtrl.dispose();

    if (delta != null && sl.isRegistered<LifeGoalsService>()) {
      unawaited(HapticFeedback.mediumImpact());
      await sl<LifeGoalsService>().topUpGoal(goal.id, delta);
      await _load();
      widget.onGoalsChanged?.call();
      if (mounted) {
        SnackbarUtils.showSuccess(
          context,
          'Added ${CurrencyUtils.format(delta, decimals: 0)} to ${goal.title}',
        );
      }
    }
  }

  Future<void> _openEditorSheet({LifeGoalEntity? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final targetCtrl = TextEditingController(
      text: existing != null && existing.targetAmount > 0
          ? existing.targetAmount.toStringAsFixed(0)
          : '50000',
    );
    final savedCtrl = TextEditingController(
      text: existing != null ? existing.savedAmount.toStringAsFixed(0) : '0',
    );
    final monthlyCtrl = TextEditingController(
      text: existing != null && existing.monthlyContribution > 0
          ? existing.monthlyContribution.toStringAsFixed(0)
          : '5000',
    );
    var roundUp = existing?.roundUpEnabled ?? false;
    var selectedColor =
        existing?.colorValue ?? AppColors.moduleMoney.toARGB32();
    var selectedIcon =
        existing?.iconCodePoint ?? Icons.savings_outlined.codePoint;

    final paletteChoices = [
      (color: AppColors.moduleMoney.toARGB32(), icon: Icons.shield_outlined),
      (color: AppColors.primary.toARGB32(), icon: Icons.flight_takeoff_rounded),
      (color: AppColors.moduleTime.toARGB32(), icon: Icons.laptop_mac_rounded),
      (color: AppColors.moduleNotes.toARGB32(), icon: Icons.home_outlined),
      (color: AppColors.moduleVault.toARGB32(), icon: Icons.savings_outlined),
    ];

    final saved = await showModalBottomSheet<LifeGoalEntity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final p = ctx.palette;
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: AppRadius.topXxl,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: p.divider,
                          borderRadius: AppRadius.radiusFull,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    AppText.titleMedium(
                      existing == null
                          ? 'New Savings Pocket'
                          : 'Edit Savings Pocket',
                      color: p.heading,
                      fontWeight: FontWeight.w800,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final item in paletteChoices) ...[
                          GestureDetector(
                            onTap: () => setSheetState(() {
                              selectedColor = item.color;
                              selectedIcon = item.icon.codePoint;
                            }),
                            child: Container(
                              width: 38,
                              height: 38,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                color: Color(
                                  item.color,
                                ).withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(11),
                                border: Border.all(
                                  color: selectedColor == item.color
                                      ? Color(item.color)
                                      : AppColors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                item.icon,
                                size: 18,
                                color: Color(item.color),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: 'Goal name (e.g., Japan Trip, New MacBook)',
                        filled: true,
                        fillColor: p.surfaceMuted,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.radiusSm,
                          borderSide: BorderSide(color: p.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: targetCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Target (${CurrencyUtils.symbol})',
                              filled: true,
                              fillColor: p.surfaceMuted,
                              border: OutlineInputBorder(
                                borderRadius: AppRadius.radiusSm,
                                borderSide: BorderSide(color: p.border),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: savedCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Saved so far',
                              filled: true,
                              fillColor: p.surfaceMuted,
                              border: OutlineInputBorder(
                                borderRadius: AppRadius.radiusSm,
                                borderSide: BorderSide(color: p.border),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: monthlyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText:
                            'Planned monthly top-up (${CurrencyUtils.symbol})',
                        filled: true,
                        fillColor: p.surfaceMuted,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.radiusSm,
                          borderSide: BorderSide(color: p.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      value: roundUp,
                      activeTrackColor: AppColors.moduleMoney,
                      title: AppText.bodyMedium(
                        'Auto Round-Up destination',
                        color: p.heading,
                        fontWeight: FontWeight.w600,
                      ),
                      subtitle: AppText.labelSmall(
                        'Suggest sweeping spare change into this pocket',
                        color: p.caption,
                      ),
                      onChanged: (v) => setSheetState(() => roundUp = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (existing != null) ...[
                          TextButton(
                            onPressed: () async {
                              if (sl.isRegistered<LifeGoalsService>()) {
                                await sl<LifeGoalsService>().deleteGoal(
                                  existing.id,
                                );
                              }
                              if (ctx.mounted) Navigator.of(ctx).pop();
                            },
                            child: const AppText(
                              'Delete',
                              color: AppColors.error,
                            ),
                          ),
                          const Spacer(),
                        ],
                        Expanded(
                          flex: existing == null ? 1 : 0,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.moduleMoney,
                              foregroundColor: AppColors.textWhite,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 13,
                              ),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.radiusMd,
                              ),
                            ),
                            onPressed: () {
                              final title = titleCtrl.text.trim();
                              final target =
                                  double.tryParse(targetCtrl.text.trim()) ?? 0;
                              final savedAmt =
                                  double.tryParse(savedCtrl.text.trim()) ?? 0;
                              final monthly =
                                  double.tryParse(monthlyCtrl.text.trim()) ?? 0;
                              if (title.isEmpty || target <= 0) return;
                              Navigator.of(ctx).pop(
                                LifeGoalEntity(
                                  id: existing?.id ?? 0,
                                  title: title,
                                  targetAmount: target,
                                  savedAmount: savedAmt,
                                  monthlyContribution: monthly,
                                  roundUpEnabled: roundUp,
                                  colorValue: selectedColor,
                                  iconCodePoint: selectedIcon,
                                ),
                              );
                            },
                            child: AppText(
                              existing == null
                                  ? 'Create Pocket'
                                  : 'Save Changes',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );

    titleCtrl.dispose();
    targetCtrl.dispose();
    savedCtrl.dispose();
    monthlyCtrl.dispose();

    if (saved != null && sl.isRegistered<LifeGoalsService>()) {
      await sl<LifeGoalsService>().saveGoal(saved);
    }
    await _load();
    widget.onGoalsChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    if (!_loaded) return const SizedBox.shrink();

    final totalSaved = _goals.fold<double>(0, (s, g) => s + g.savedAmount);

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      'Savings Pockets',
                      style: text.titleSmall?.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        color: palette.heading,
                      ),
                    ),
                    if (_goals.isNotEmpty)
                      AppText(
                        '${CurrencyUtils.format(totalSaved, decimals: 0)} set aside across ${_goals.length} ${_goals.length == 1 ? 'goal' : 'goals'}',
                        style: text.labelSmall?.copyWith(
                          color: palette.caption,
                        ),
                      ),
                  ],
                ),
              ),
              TextButton.icon(
                key: const ValueKey('add_savings_pocket_btn'),
                onPressed: () => _openEditorSheet(),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: AppColors.moduleMoney,
                ),
                label: const AppText.labelSmall(
                  'New Pocket',
                  color: AppColors.moduleMoney,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          HorizontalFadeStrip(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 22),
              child: Row(
                children: [
                  for (var i = 0; i < _goals.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    _PocketTile(
                      goal: _goals[i],
                      onTopUp: () => _openTopUpDialog(_goals[i]),
                      onEdit: () => _openEditorSheet(existing: _goals[i]),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PocketTile extends StatelessWidget {
  final LifeGoalEntity goal;
  final VoidCallback onTopUp;
  final VoidCallback onEdit;

  const _PocketTile({
    required this.goal,
    required this.onTopUp,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final pct = (goal.progress * 100).round();
    final accent = goal.accentColor;

    return Container(
      width: 224,
      padding: const EdgeInsets.all(14),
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
              SizedBox(
                width: 36,
                height: 36,
                child: CustomPaint(
                  painter: _PocketArcPainter(
                    progress: goal.progress,
                    color: accent,
                    trackColor: palette.surfaceMuted,
                  ),
                  child: Center(
                    child: Icon(
                      _resolvePocketIcon(goal.iconCodePoint),
                      size: 15,
                      color: accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: onEdit,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText(
                        goal.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelLarge?.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: palette.heading,
                        ),
                      ),
                      AppText(
                        '$pct% funded',
                        style: text.labelSmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppText(
            CurrencyUtils.format(goal.savedAmount, decimals: 0),
            style: text.titleMedium?.copyWith(
              fontSize: 16.5,
              fontWeight: FontWeight.w800,
              color: palette.heading,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          AppText(
            'of ${CurrencyUtils.format(goal.targetAmount, decimals: 0)}, ${goal.projectedEtaLabel}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall?.copyWith(
              fontSize: 10.5,
              color: palette.caption,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: goal.roundUpEnabled
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: AppText.labelSmall(
                            'Round-Up',
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: accent,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 6),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onTopUp,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4.5,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText.labelSmall(
                    '+ Top Up',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static IconData _resolvePocketIcon(int codePoint) {
    if (codePoint == Icons.shield_outlined.codePoint) {
      return Icons.shield_outlined;
    }
    if (codePoint == Icons.flight_takeoff_rounded.codePoint) {
      return Icons.flight_takeoff_rounded;
    }
    if (codePoint == Icons.laptop_mac_rounded.codePoint) {
      return Icons.laptop_mac_rounded;
    }
    if (codePoint == Icons.home_outlined.codePoint) {
      return Icons.home_outlined;
    }
    return Icons.savings_outlined;
  }
}

class _PocketArcPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;

  const _PocketArcPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 2.5;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0.005) return;
    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _PocketArcPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor;
}
