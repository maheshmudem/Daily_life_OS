import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/widgets/app_text.dart';

/// Reusable password input with visibility toggle and an optional strength hint
/// (enabled on registration and password-reset flows).
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hintText;
  final Key? fieldKey;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool showStrengthHint;
  final bool enabled;
  final Iterable<String>? autofillHints;

  const PasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.fieldKey,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.onChanged,
    this.showStrengthHint = false,
    this.enabled = true,
    this.autofillHints,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  ({String label, Color color, double progress}) _evaluateStrength(
    String value,
  ) {
    if (value.isEmpty) {
      return (
        label: 'Use at least 8 characters.',
        color: AppColors.textCaption,
        progress: 0.0,
      );
    }
    var score = 0;
    if (value.length >= 8) score++;
    if (value.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(value) && RegExp(r'[a-z]').hasMatch(value)) {
      score++;
    }
    if (RegExp(r'[0-9]').hasMatch(value) ||
        RegExp(r'[^A-Za-z0-9]').hasMatch(value)) {
      score++;
    }
    if (value.length < 8) {
      return (
        label: 'Too short — add ${8 - value.length} more.',
        color: AppColors.error,
        progress: 0.25,
      );
    }
    if (score <= 2) {
      return (
        label: 'Fair — add numbers or extra length to strengthen.',
        color: AppColors.warning,
        progress: 0.55,
      );
    }
    if (score == 3) {
      return (label: 'Good password', color: AppColors.primary, progress: 0.80);
    }
    return (label: 'Strong password', color: AppColors.success, progress: 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final strength = widget.showStrengthHint
        ? _evaluateStrength(widget.controller.text)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: widget.fieldKey,
          controller: widget.controller,
          enabled: widget.enabled,
          obscureText: _obscured,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          onSubmitted: widget.onSubmitted,
          onChanged: (val) {
            if (widget.showStrengthHint) setState(() {});
            widget.onChanged?.call(val);
          },
          style: text.bodyMedium?.copyWith(color: palette.heading),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hintText,
            filled: true,
            fillColor: palette.card,
            border: OutlineInputBorder(
              borderRadius: AppRadius.radiusMd,
              borderSide: BorderSide(color: palette.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.radiusMd,
              borderSide: BorderSide(color: palette.border),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: AppRadius.radiusMd,
              borderSide: BorderSide(color: AppColors.primary, width: 1.5),
            ),
            suffixIcon: IconButton(
              tooltip: _obscured ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _obscured = !_obscured),
              icon: Icon(
                _obscured
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 20,
                color: palette.caption,
              ),
            ),
          ),
        ),
        if (strength != null) ...[
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: AppRadius.radiusFull,
            child: LinearProgressIndicator(
              value: strength.progress,
              minHeight: 3,
              backgroundColor: palette.surfaceMuted,
              valueColor: AlwaysStoppedAnimation<Color>(strength.color),
            ),
          ),
          const SizedBox(height: 4),
          AppText(
            strength.label,
            style: text.caption.copyWith(
              color: widget.controller.text.isEmpty
                  ? palette.caption
                  : strength.color,
            ),
          ),
        ],
      ],
    );
  }
}
