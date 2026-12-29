import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/app_spacing.dart';
import '../../config/theme/theme_context.dart';
import 'app_inset_group.dart';
import 'app_text.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? helperText;
  final bool isPassword;
  final bool showExternalLabel;
  final bool showClearButton;
  final bool autofocus;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final int maxLines;
  final int? minLines;
  final TextCapitalization textCapitalization;
  final void Function(String)? onChanged;
  final TextInputAction? textInputAction;
  final void Function(String)? onFieldSubmitted;
  final String? prefix;
  final String? prefixText;
  final FocusNode? focusNode;
  final Color? accentColor;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.helperText,
    this.isPassword = false,
    this.showExternalLabel = false,
    this.showClearButton = true,
    this.autofocus = false,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.textInputAction,
    this.onFieldSubmitted,
    this.prefix,
    this.prefixText,
    this.focusNode,
    this.accentColor,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = true;
  FocusNode? _ownedFocusNode;
  bool _isFocused = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_handleFocusChange);
    _isFocused = _effectiveFocusNode.hasFocus;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_handleFocusChange);
      _effectiveFocusNode.addListener(_handleFocusChange);
      _isFocused = _effectiveFocusNode.hasFocus;
    }
  }

  void _handleFocusChange() {
    if (!mounted) return;
    final next = _effectiveFocusNode.hasFocus;
    if (next != _isFocused) {
      setState(() => _isFocused = next);
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChange);
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  Widget? _buildSuffix(BuildContext context) {
    final p = context.palette;
    if (widget.isPassword) {
      return IconButton(
        icon: Icon(
          _obscureText
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          color: p.caption,
          size: 19,
        ),
        onPressed: () => setState(() => _obscureText = !_obscureText),
      );
    }
    if (widget.suffixIcon != null) return widget.suffixIcon;
    if (!widget.showClearButton || !widget.enabled || widget.maxLines > 1) {
      return null;
    }
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: widget.controller,
      builder: (context, val, _) {
        if (!_isFocused || val.text.isEmpty) return const SizedBox.shrink();
        return IconButton(
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          icon: Icon(Icons.cancel_rounded, size: 17, color: p.caption),
          onPressed: () {
            widget.controller.clear();
            widget.onChanged?.call('');
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final accent = widget.accentColor ?? AppColors.primary;
    final fillColor = _isFocused ? p.card : p.surfaceMuted;

    final field = TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscureText,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.inputFormatters,
      validator: widget.validator,
      enabled: widget.enabled,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      minLines: widget.isPassword ? 1 : widget.minLines,
      textCapitalization: widget.textCapitalization,
      onChanged: widget.onChanged,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      focusNode: _effectiveFocusNode,
      style: text.bodyMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: p.heading,
      ),
      decoration: InputDecoration(
        labelText: widget.showExternalLabel || widget.label.isEmpty
            ? null
            : widget.label,
        hintText: widget.hint ?? (widget.showExternalLabel ? null : null),
        helperText: widget.helperText,
        helperStyle: text.labelSmall?.copyWith(color: p.caption),
        prefix: widget.prefix != null ? AppText(widget.prefix!) : null,
        prefixText: widget.prefixText,
        prefixStyle: text.bodyMedium?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: p.heading,
        ),
        prefixIcon: widget.prefixIcon,
        suffixIcon: _buildSuffix(context),
        filled: true,
        fillColor: fillColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 14,
        ),
        labelStyle: text.bodyMedium?.copyWith(color: p.caption),
        floatingLabelStyle: text.labelMedium?.copyWith(
          color: accent,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: text.bodyMedium?.copyWith(fontSize: 14.5, color: p.caption),
        border: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: p.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: p.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: accent, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: p.divider.withValues(alpha: 0.6)),
        ),
      ),
    );

    if (!widget.showExternalLabel || widget.label.isEmpty) {
      return field;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [AppFieldLabel(widget.label), field],
    );
  }
}
