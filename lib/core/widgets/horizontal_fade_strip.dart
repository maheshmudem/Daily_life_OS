import 'package:flutter/material.dart';

import '../../config/theme/theme_context.dart';

/// Wraps any horizontally scrolling chip/pill row with a soft right-edge fade
/// using a zero-`saveLayer` gradient overlay (replacing costly `ShaderMask`
/// offscreen buffers during fast vertical and horizontal scrolling).
class HorizontalFadeStrip extends StatelessWidget {
  final Widget child;
  final double fadeStart;
  final double fadeWidth;
  final Color? fadeColor;

  const HorizontalFadeStrip({
    super.key,
    required this.child,
    this.fadeStart = 0.90,
    this.fadeWidth = 26,
    this.fadeColor,
  });

  @override
  Widget build(BuildContext context) {
    final edgeColor = fadeColor ?? context.palette.scaffold;

    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          width: fadeWidth,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [edgeColor.withValues(alpha: 0.0), edgeColor],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
