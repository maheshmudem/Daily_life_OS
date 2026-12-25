import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/theme_context.dart';
import 'app_text.dart';

/// Tactile cross-module action pill connecting items across Time, Money, Notes,
/// and Vault (e.g. "Log payment", "Save 1y warranty", "@Market · 4").
class AppCrossLinkChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color accentColor;
  final VoidCallback onTap;
  final bool emphasized;

  const AppCrossLinkChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.accentColor = AppColors.primary,
    this.emphasized = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 148),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: emphasized
                  ? accentColor.withValues(alpha: palette.isDark ? 0.24 : 0.14)
                  : palette.surfaceMuted,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: accentColor.withValues(
                  alpha: emphasized
                      ? (palette.isDark ? 0.50 : 0.35)
                      : (palette.isDark ? 0.30 : 0.20),
                ),
              ),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 13, color: accentColor),
                  const SizedBox(width: 5),
                  AppText(
                    label,
                    maxLines: 1,
                    style: text.labelSmall?.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: emphasized ? accentColor : palette.heading,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
