import 'package:flutter/material.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/app_spacing.dart';
import '../../config/theme/theme_context.dart';
import 'app_text.dart';
import 'staggered_fade_slide.dart';

/// Flagship modular Bento card with optional top radial accent wash, sentence-case
/// title/subtitle header, right-aligned trailing metric/action slot, hairline
/// border, and tactile [PressableScale] feedback.
class AppBentoCard extends StatelessWidget {
  final Widget child;
  final String? title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Widget? trailing;
  final Color accentColor;
  final bool showAccentWash;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  const AppBentoCard({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.leadingIcon,
    this.trailing,
    this.accentColor = AppColors.primary,
    this.showAccentWash = false,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    final cardBody = Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: borderColor ?? palette.divider),
        gradient: showAccentWash
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: const [0.0, 0.42, 1.0],
                colors: [
                  Color.alphaBlend(
                    accentColor.withValues(alpha: palette.isDark ? 0.16 : 0.08),
                    palette.card,
                  ),
                  palette.card,
                  palette.card,
                ],
              )
            : null,
        boxShadow: [
          BoxShadow(
            color: (palette.isDark ? AppColors.black : AppColors.shadowColor)
                .withValues(alpha: palette.isDark ? 0.30 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null || trailing != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (leadingIcon != null) ...[
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: accentColor.withValues(
                          alpha: palette.isDark ? 0.22 : 0.12,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(leadingIcon, size: 15, color: accentColor),
                    ),
                    const SizedBox(width: 10),
                  ],
                  if (title != null)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppText(
                            title!,
                            style: text.titleSmall?.copyWith(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                              color: palette.heading,
                            ),
                          ),
                          if (subtitle != null && subtitle!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            AppText(
                              subtitle!,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                color: palette.caption,
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  else
                    const Spacer(),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    Flexible(flex: 0, child: trailing!),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            child,
          ],
        ),
      ),
    );

    return PressableScale(onTap: onTap, child: cardBody);
  }
}
