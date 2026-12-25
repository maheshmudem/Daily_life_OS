import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/theme_context.dart';
import 'app_text.dart';

/// Option descriptor for [AppSegmentedControl].
@immutable
class AppSegmentOption<T> {
  final T value;
  final String label;
  final IconData? icon;
  final String? badge;

  const AppSegmentOption({
    required this.value,
    required this.label,
    this.icon,
    this.badge,
  });
}

/// Sliding-pill segmented switcher designed for compact `320px` viewports and
/// `1.25x` accessibility font scaling without clipping or text ellipsis.
class AppSegmentedControl<T> extends StatelessWidget {
  final List<AppSegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final Color accentColor;
  final double height;

  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.accentColor = AppColors.primary,
    this.height = 38,
  });

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    final palette = context.palette;
    final text = context.text;
    final selectedIndex = options
        .indexWhere((opt) => opt.value == selected)
        .clamp(0, options.length - 1);

    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: palette.divider),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final itemWidth = constraints.maxWidth / options.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 210),
                curve: Curves.easeOutCubic,
                left: selectedIndex * itemWidth,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: accentColor.withValues(
                        alpha: palette.isDark ? 0.45 : 0.25,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(
                          alpha: palette.isDark ? 0.25 : 0.06,
                        ),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: options.map((opt) {
                  final isSelected = opt.value == selected;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (opt.value != selected) {
                          unawaited(HapticFeedback.selectionClick());
                          onChanged(opt.value);
                        }
                      },
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (opt.icon != null) ...[
                                  Icon(
                                    opt.icon,
                                    size: 14,
                                    color: isSelected
                                        ? accentColor
                                        : palette.caption,
                                  ),
                                  const SizedBox(width: 5),
                                ],
                                AppText(
                                  opt.label,
                                  maxLines: 1,
                                  style: text.labelMedium?.copyWith(
                                    fontSize: 12.5,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? palette.heading
                                        : palette.caption,
                                  ),
                                ),
                                if (opt.badge != null &&
                                    opt.badge!.isNotEmpty) ...[
                                  const SizedBox(width: 5),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? accentColor.withValues(alpha: 0.14)
                                          : palette.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: AppText(
                                      opt.badge!,
                                      style: text.labelSmall?.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: isSelected
                                            ? accentColor
                                            : palette.caption,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
        },
      ),
    );
  }
}
