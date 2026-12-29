import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/app_spacing.dart';
import '../../config/theme/theme_context.dart';

/// Unified 44dp tonal search pill shared across Planner, Notes, Money, Vault,
/// and picker sheets. Transitions smoothly to an active focus ring and offers
/// an instant clear button plus optional trailing control slot.
class SearchBarWidget extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final Duration debounceDuration;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool autofocus;
  final Color? accentColor;
  final Widget? trailing;
  final double height;

  const SearchBarWidget({
    super.key,
    this.hintText = 'Search...',
    required this.onChanged,
    this.onClear,
    this.debounceDuration = const Duration(milliseconds: 250),
    this.controller,
    this.focusNode,
    this.autofocus = false,
    this.accentColor,
    this.trailing,
    this.height = 44,
  });

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late final TextEditingController _controller;
  FocusNode? _ownedFocusNode;
  Timer? _debounce;
  bool _isFocused = false;

  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownedFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _focusNode.addListener(_handleFocus);
    _isFocused = _focusNode.hasFocus;
  }

  void _handleFocus() {
    if (!mounted) return;
    final next = _focusNode.hasFocus;
    if (next != _isFocused) {
      setState(() => _isFocused = next);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focusNode.removeListener(_handleFocus);
    _ownedFocusNode?.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (widget.debounceDuration == Duration.zero) {
      widget.onChanged(query);
      return;
    }
    _debounce = Timer(widget.debounceDuration, () {
      widget.onChanged(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = context.text;
    final accent = widget.accentColor ?? AppColors.primary;

    final field = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      height: widget.height,
      decoration: BoxDecoration(
        color: _isFocused ? p.card : p.surfaceMuted,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(
          color: _isFocused ? accent : p.divider,
          width: _isFocused ? 1.4 : 1.0,
        ),
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        autofocus: widget.autofocus,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        style: text.bodyMedium?.copyWith(fontSize: 14, color: p.heading),
        decoration: InputDecoration(
          isDense: true,
          hintText: widget.hintText,
          hintStyle: text.bodyMedium?.copyWith(
            fontSize: 13.5,
            color: p.caption,
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: _isFocused ? accent : p.caption,
            size: 18,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 40,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, child) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                icon: Icon(Icons.cancel_rounded, size: 17, color: p.caption),
                onPressed: () {
                  _debounce?.cancel();
                  _controller.clear();
                  widget.onChanged('');
                  widget.onClear?.call();
                },
              );
            },
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: 11,
          ),
        ),
      ),
    );

    if (widget.trailing == null) return field;

    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: AppSpacing.xs),
        widget.trailing!,
      ],
    );
  }
}
