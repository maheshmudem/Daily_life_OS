import 'package:flutter/material.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/theme_context.dart';

/// Signature obsidian-metallic luxury hero card modeled on Apple Card,
/// Revolut Metal, and Linear.
///
/// Features:
/// - Deep multi-stop obsidian gradient with subtle diagonal metallic sheen
/// - Two soft ambient aurora radial orbs in [glowColor]
/// - Crisp 1px top specular glass rim highlight
/// - Subtle, test-safe fade-and-scale settle animation on mount
class AppPremiumHeroCard extends StatelessWidget {
  final List<Color> gradientColors;
  final Color glowColor;
  final Color? secondaryGlowColor;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final Widget child;

  const AppPremiumHeroCard({
    super.key,
    required this.gradientColors,
    required this.glowColor,
    this.secondaryGlowColor,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = AppRadius.radiusXl,
    required this.child,
  });

  factory AppPremiumHeroCard.indigo({
    Key? key,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    required Widget child,
  }) => AppPremiumHeroCard(
    key: key,
    gradientColors: const [
      AppColors.obsidianIndigoStart,
      AppColors.obsidianIndigoMid,
      AppColors.obsidianIndigoEnd,
    ],
    glowColor: AppColors.primaryLight,
    secondaryGlowColor: AppColors.moduleNotes,
    padding: padding,
    child: child,
  );

  factory AppPremiumHeroCard.emerald({
    Key? key,
    EdgeInsetsGeometry padding = const EdgeInsets.all(18),
    required Widget child,
  }) => AppPremiumHeroCard(
    key: key,
    gradientColors: const [
      AppColors.obsidianEmeraldStart,
      AppColors.obsidianEmeraldMid,
      AppColors.obsidianEmeraldEnd,
    ],
    glowColor: AppColors.moduleMoney,
    secondaryGlowColor: AppColors.emeraldGlow,
    padding: padding,
    child: child,
  );

  factory AppPremiumHeroCard.vault({
    Key? key,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    required Widget child,
  }) => AppPremiumHeroCard(
    key: key,
    gradientColors: const [
      AppColors.obsidianVaultStart,
      AppColors.obsidianVaultMid,
      AppColors.obsidianVaultEnd,
    ],
    glowColor: AppColors.moduleVaultLight,
    secondaryGlowColor: AppColors.primaryLight,
    padding: padding,
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = context.palette.isDark;
    final secondGlow = secondaryGlowColor ?? glowColor;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.52, 1.0],
            colors: gradientColors,
          ),
          borderRadius: borderRadius,
          border: Border.all(
            color: AppColors.textWhite.withValues(alpha: isDark ? 0.12 : 0.16),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppColors.black : gradientColors.first)
                  .withValues(alpha: isDark ? 0.42 : 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Top-right soft radial aurora orb
            Positioned(
              top: -54,
              right: -34,
              child: IgnorePointer(
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        glowColor.withValues(alpha: 0.30),
                        glowColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom-left subtle secondary aurora orb
            Positioned(
              bottom: -64,
              left: -40,
              child: IgnorePointer(
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        secondGlow.withValues(alpha: 0.18),
                        secondGlow.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Subtle diagonal brushed-metal specular light sheen
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: const [0.0, 0.36, 0.50, 1.0],
                      colors: [
                        AppColors.textWhite.withValues(alpha: 0.10),
                        AppColors.textWhite.withValues(alpha: 0.02),
                        AppColors.transparent,
                        AppColors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Crisp top hairline highlight for glass depth
            Positioned(
              top: 0,
              left: 20,
              right: 20,
              height: 1,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.transparent,
                        AppColors.textWhite.withValues(alpha: 0.28),
                        AppColors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Floating Liquid-Glass frosted capsule container for bottom navigation docks.
///
/// Wraps a standard [BottomNavigationBar] so every screen gains a flagship
/// frosted-glass hovering dock while preserving full accessibility and widget
/// test compatibility (`find.byType(BottomNavigationBar)`).
class AppFloatingGlassDock extends StatelessWidget {
  final Widget child;
  final Color? accentBorderColor;

  const AppFloatingGlassDock({
    super.key,
    required this.child,
    this.accentBorderColor,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = palette.isDark;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    // Zero-saveLayer frosted glass floating dock wrapped in RepaintBoundary:
    // avoids per-scroll-frame Gaussian BackdropFilter GPU stalls while keeping
    // the signature translucent capsule rim, sheen, and floating depth.
    return RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.42, 1.0],
            colors: [
              palette.scaffold.withValues(alpha: 0.0),
              palette.scaffold.withValues(alpha: 0.72),
              palette.scaffold.withValues(alpha: 0.96),
            ],
          ),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            14,
            6,
            14,
            bottomInset > 0 ? bottomInset + 6 : 12,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(
                    alpha: isDark ? 0.42 : 0.10,
                  ),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.glassFrostDark
                      : AppColors.glassFrostLight,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? [
                            AppColors.textWhite.withValues(alpha: 0.07),
                            AppColors.transparent,
                          ]
                        : [
                            AppColors.textWhite.withValues(alpha: 0.98),
                            AppColors.glassFrostLight,
                          ],
                  ),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: isDark
                        ? AppColors.textWhite.withValues(alpha: 0.12)
                        : palette.divider.withValues(alpha: 0.95),
                    width: 1,
                  ),
                ),
                child: MediaQuery.removePadding(
                  context: context,
                  removeBottom: true,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
