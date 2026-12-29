import 'package:flutter/material.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../domain/entities/money_insights.dart';

/// Unified 38dp segmented selector for switching between Weekly, Monthly,
/// 6-Month, and Yearly horizons (`1W | 1M | 6M | 1Y`).
class PeriodSelectorBar extends StatelessWidget {
  final MoneyPeriod selected;
  final ValueChanged<MoneyPeriod> onChanged;
  final bool useShortLabels;

  const PeriodSelectorBar({
    super.key,
    required this.selected,
    required this.onChanged,
    this.useShortLabels = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppSegmentedControl<MoneyPeriod>(
      selected: selected,
      onChanged: onChanged,
      accentColor: AppColors.moduleMoney,
      height: 38,
      options: MoneyPeriod.values
          .map(
            (period) => AppSegmentOption<MoneyPeriod>(
              value: period,
              label: useShortLabels
                  ? '${period.label} (${period.shortTag})'
                  : period.label,
            ),
          )
          .toList(),
    );
  }
}
