import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/theme_context.dart';
import 'app_text.dart';

/// Non-destructive spring-back horizontal swipe action wrapper.
///
/// - Drag right past threshold -> triggers [onSwipeRight] (e.g. Complete / Log payment)
/// - Drag left past threshold -> triggers [onSwipeLeft] (e.g. Snooze / Push to timeline)
/// Rebounds smoothly after release instead of removing the row from the tree.
class AppSwipeActionRow extends StatefulWidget {
  final Widget child;
  final VoidCallback? onSwipeRight;
  final String rightLabel;
  final IconData rightIcon;
  final Color rightColor;
  final VoidCallback? onSwipeLeft;
  final String leftLabel;
  final IconData leftIcon;
  final Color leftColor;
  final BorderRadius borderRadius;

  const AppSwipeActionRow({
    super.key,
    required this.child,
    this.onSwipeRight,
    this.rightLabel = 'Complete',
    this.rightIcon = Icons.check_circle_outline_rounded,
    this.rightColor = AppColors.success,
    this.onSwipeLeft,
    this.leftLabel = 'Snooze',
    this.leftIcon = Icons.schedule_rounded,
    this.leftColor = AppColors.moduleTime,
    this.borderRadius = AppRadius.radiusMd,
  });

  @override
  State<AppSwipeActionRow> createState() => _AppSwipeActionRowState();
}

class _AppSwipeActionRowState extends State<AppSwipeActionRow> {
  static const double _triggerThreshold = 68.0;
  static const double _maxDragExtent = 108.0;

  double _dragOffset = 0.0;
  bool _thresholdArmed = false;

  void _handleDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0.0;
    var next = _dragOffset + delta;
    if (widget.onSwipeRight == null && next > 0) next = 0;
    if (widget.onSwipeLeft == null && next < 0) next = 0;
    next = next.clamp(-_maxDragExtent, _maxDragExtent);

    final armed = next.abs() >= _triggerThreshold;
    if (armed && !_thresholdArmed) {
      unawaited(HapticFeedback.mediumImpact());
    }
    setState(() {
      _dragOffset = next;
      _thresholdArmed = armed;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final finalOffset = _dragOffset;
    setState(() {
      _dragOffset = 0.0;
      _thresholdArmed = false;
    });
    if (finalOffset >= _triggerThreshold && widget.onSwipeRight != null) {
      widget.onSwipeRight!();
    } else if (finalOffset <= -_triggerThreshold &&
        widget.onSwipeLeft != null) {
      widget.onSwipeLeft!();
    }
  }

  void _handleDragCancel() {
    if (_dragOffset != 0) {
      setState(() {
        _dragOffset = 0.0;
        _thresholdArmed = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onSwipeRight == null && widget.onSwipeLeft == null) {
      return widget.child;
    }
    final palette = context.palette;
    final isRight = _dragOffset > 0;
    final activeColor = isRight ? widget.rightColor : widget.leftColor;
    final activeIcon = isRight ? widget.rightIcon : widget.leftIcon;
    final activeLabel = isRight ? widget.rightLabel : widget.leftLabel;

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_dragOffset.abs() > 1)
            Positioned.fill(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: activeColor.withValues(
                    alpha: _thresholdArmed
                        ? (palette.isDark ? 0.30 : 0.20)
                        : (palette.isDark ? 0.16 : 0.10),
                  ),
                  borderRadius: widget.borderRadius,
                ),
                alignment: isRight
                    ? Alignment.centerLeft
                    : Alignment.centerRight,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isRight) ...[
                      AppText.captionBold(activeLabel, color: activeColor),
                      const SizedBox(width: 6),
                    ],
                    Icon(activeIcon, size: 18, color: activeColor),
                    if (isRight) ...[
                      const SizedBox(width: 6),
                      AppText.captionBold(activeLabel, color: activeColor),
                    ],
                  ],
                ),
              ),
            ),
          GestureDetector(
            onHorizontalDragUpdate: _handleDragUpdate,
            onHorizontalDragEnd: _handleDragEnd,
            onHorizontalDragCancel: _handleDragCancel,
            child: AnimatedContainer(
              duration: _dragOffset == 0
                  ? const Duration(milliseconds: 190)
                  : Duration.zero,
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(_dragOffset, 0, 0),
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}
