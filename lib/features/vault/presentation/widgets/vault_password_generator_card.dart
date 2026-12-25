import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/widgets/app_text.dart';

/// Modular extracted Vault password entropy generator card.
class VaultPasswordGeneratorCard extends StatelessWidget {
  final int length;
  final String previewPassword;
  final ValueChanged<int> onLengthChanged;
  final VoidCallback onRegenerate;
  final VoidCallback onCopy;

  const VaultPasswordGeneratorCard({
    super.key,
    required this.length,
    required this.previewPassword,
    required this.onLengthChanged,
    required this.onRegenerate,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.password_rounded,
                size: 18,
                color: AppColors.moduleVault,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: AppText(
                  'Password generator',
                  style: text.titleSmall?.copyWith(
                    color: palette.heading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              AppText(
                '$length chars',
                style: text.labelSmall?.copyWith(
                  color: palette.caption,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: AppRadius.radiusSm,
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: AppText(
                    previewPassword,
                    style: text.monoCode.copyWith(color: palette.heading),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  tooltip: 'Generate another',
                  onPressed: onRegenerate,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  tooltip: 'Copy password',
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
          Slider(
            value: length.toDouble().clamp(8, 32),
            min: 8,
            max: 32,
            divisions: 24,
            activeColor: AppColors.moduleVault,
            onChanged: (v) => onLengthChanged(v.round()),
          ),
        ],
      ),
    );
  }
}
