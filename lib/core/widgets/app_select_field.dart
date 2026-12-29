import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/theme/app_colors.dart';
import '../../config/theme/app_radius.dart';
import '../../config/theme/app_spacing.dart';
import '../../config/theme/theme_context.dart';
import 'app_bottom_sheet.dart';
import 'app_inset_group.dart';
import 'app_text.dart';
import 'search_bar_widget.dart';

/// Option model for [AppSelectField].
@immutable
class AppSelectOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final String? trailingText;
  final IconData? icon;
  final Color? tintColor;

  const AppSelectOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.trailingText,
    this.icon,
    this.tintColor,
  });
}

/// Thumb-zone bottom-sheet selector replacing legacy Material
/// `DropdownButton` / `DropdownButtonFormField` controls.
class AppSelectField<T> extends StatelessWidget {
  final String label;
  final String? sheetTitle;
  final String placeholder;
  final T? value;
  final List<AppSelectOption<T>> options;
  final ValueChanged<T> onChanged;
  final IconData? prefixIcon;
  final Color? accentColor;
  final bool enabled;
  final bool showSearchWhenLong;

  const AppSelectField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.sheetTitle,
    this.placeholder = 'Choose an option',
    this.prefixIcon,
    this.accentColor,
    this.enabled = true,
    this.showSearchWhenLong = true,
  });

  AppSelectOption<T>? get _selectedOption {
    for (final opt in options) {
      if (opt.value == value) return opt;
    }
    return null;
  }

  Future<void> _openPicker(BuildContext context) async {
    if (!enabled || options.isEmpty) return;
    unawaited(HapticFeedback.selectionClick());
    final picked = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => _AppSelectPickerSheet<T>(
        title: sheetTitle ?? label,
        options: options,
        selectedValue: value,
        accentColor: accentColor ?? AppColors.primary,
        showSearch: showSearchWhenLong && options.length > 6,
      ),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final selected = _selectedOption;
    final accent = selected?.tintColor ?? accentColor ?? AppColors.primary;
    final effectiveIcon = selected?.icon ?? prefixIcon;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty) AppFieldLabel(label),
        Material(
          color: p.surfaceMuted,
          borderRadius: AppRadius.radiusMd,
          child: InkWell(
            borderRadius: AppRadius.radiusMd,
            onTap: enabled ? () => _openPicker(context) : null,
            child: Container(
              constraints: const BoxConstraints(minHeight: 50),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: AppRadius.radiusMd,
                border: Border.all(color: p.divider, width: 1),
              ),
              child: Row(
                children: [
                  if (effectiveIcon != null) ...[
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: p.isDark ? 0.2 : 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(effectiveIcon, size: 16, color: accent),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppText(
                          selected?.label ?? placeholder,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyMedium?.copyWith(
                            fontSize: 14.5,
                            fontWeight: selected != null
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: selected != null ? p.heading : p.caption,
                          ),
                        ),
                        if (selected?.subtitle != null &&
                            selected!.subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 1),
                          AppText(
                            selected.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: t.labelSmall?.copyWith(
                              fontSize: 11.5,
                              color: p.caption,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (selected?.trailingText != null) ...[
                    const SizedBox(width: 8),
                    AppText(
                      selected!.trailingText!,
                      style: t.labelMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: p.heading,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const SizedBox(width: 6),
                  Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: p.caption,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AppSelectPickerSheet<T> extends StatefulWidget {
  final String title;
  final List<AppSelectOption<T>> options;
  final T? selectedValue;
  final Color accentColor;
  final bool showSearch;

  const _AppSelectPickerSheet({
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.accentColor,
    required this.showSearch,
  });

  @override
  State<_AppSelectPickerSheet<T>> createState() =>
      _AppSelectPickerSheetState<T>();
}

class _AppSelectPickerSheetState<T> extends State<_AppSelectPickerSheet<T>> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final t = context.text;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.options
        : widget.options
              .where(
                (o) =>
                    o.label.toLowerCase().contains(q) ||
                    (o.subtitle?.toLowerCase().contains(q) ?? false),
              )
              .toList();

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.72,
        ),
        child: AppBottomSheetContainer(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageGutter,
            AppSpacing.sm,
            AppSpacing.pageGutter,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppText.titleMedium(
                      widget.title,
                      color: p.heading,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded, size: 20, color: p.caption),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 32,
                      minHeight: 32,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              if (widget.showSearch) ...[
                const SizedBox(height: 10),
                SearchBarWidget(
                  hintText: 'Search ${widget.title.toLowerCase()}...',
                  debounceDuration: Duration.zero,
                  accentColor: widget.accentColor,
                  onChanged: (val) => setState(() => _query = val),
                ),
              ],
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: AppInsetGroup(
                    backgroundColor: p.surfaceMuted.withValues(
                      alpha: p.isDark ? 0.55 : 0.65,
                    ),
                    children: filtered.map((opt) {
                      final isSelected = opt.value == widget.selectedValue;
                      final tint = opt.tintColor ?? widget.accentColor;
                      return Material(
                        color: isSelected
                            ? tint.withValues(alpha: p.isDark ? 0.16 : 0.08)
                            : AppColors.transparent,
                        child: InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            Navigator.of(context).pop(opt.value);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                if (opt.icon != null) ...[
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: tint.withValues(
                                        alpha: p.isDark ? 0.2 : 0.12,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      opt.icon,
                                      size: 17,
                                      color: tint,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppText(
                                        opt.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: t.titleSmall?.copyWith(
                                          fontSize: 14.5,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: p.heading,
                                        ),
                                      ),
                                      if (opt.subtitle != null &&
                                          opt.subtitle!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        AppText(
                                          opt.subtitle!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: t.labelSmall?.copyWith(
                                            color: p.caption,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (opt.trailingText != null) ...[
                                  const SizedBox(width: 8),
                                  AppText(
                                    opt.trailingText!,
                                    style: t.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: p.heading,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                                if (isSelected) ...[
                                  const SizedBox(width: 10),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 19,
                                    color: tint,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
