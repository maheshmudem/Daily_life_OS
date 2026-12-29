import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/automation/life_automation_engine.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../di/injection_container.dart';

/// Grouped "Smart Automations & Optional On-Device AI Key" settings card for
/// [ProfilePage].
class AutomationsCard extends StatefulWidget {
  const AutomationsCard({super.key});

  @override
  State<AutomationsCard> createState() => _AutomationsCardState();
}

class _AutomationsCardState extends State<AutomationsCard> {
  static const String _byokGeminiKeyPref = 'byok_gemini_api_key_v1';

  List<AutomationRecipe> _recipes = LifeAutomationEngine.defaultRecipes;
  bool _hasCustomAiKey = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      if (sl.isRegistered<LifeAutomationEngine>()) {
        final list = await sl<LifeAutomationEngine>().loadRecipes();
        if (mounted) setState(() => _recipes = list);
      }
      if (sl.isRegistered<FlutterSecureStorage>()) {
        final key = await sl<FlutterSecureStorage>().read(
          key: _byokGeminiKeyPref,
        );
        if (mounted) {
          setState(
            () => _hasCustomAiKey = key != null && key.trim().isNotEmpty,
          );
        }
      }
    } catch (_) {}
  }

  Future<void> _toggleRecipe(AutomationRecipe recipe, bool nextVal) async {
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _recipes = _recipes
          .map((r) => r.key == recipe.key ? r.copyWith(enabled: nextVal) : r)
          .toList();
    });
    if (sl.isRegistered<LifeAutomationEngine>()) {
      await sl<LifeAutomationEngine>().setRuleEnabled(recipe.key, nextVal);
    }
  }

  Future<void> _openByokDialog() async {
    final ctrl = TextEditingController();
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final p = ctx.palette;
        return AlertDialog(
          backgroundColor: p.card,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
          title: const AppText('Optional Personal AI Key'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.bodySmall(
                '100% of Daily Life OS works offline without any key. Optionally store your own Gemini API key encrypted on this device for future deep coaching.',
                color: p.secondary,
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: ctrl,
                label: _hasCustomAiKey
                    ? 'Replace saved Gemini key'
                    : 'Gemini API key',
                hint: 'Paste your API key',
                showExternalLabel: true,
                isPassword: true,
                accentColor: AppColors.primary,
              ),
            ],
          ),
          actions: [
            if (_hasCustomAiKey)
              TextButton(
                onPressed: () => Navigator.of(ctx).pop('clear'),
                child: const AppText('Remove key', color: AppColors.error),
              ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const AppText('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
              ),
              onPressed: () => Navigator.of(ctx).pop('save'),
              child: const AppText('Save securely'),
            ),
          ],
        );
      },
    );

    final rawKey = ctrl.text.trim();
    ctrl.dispose();

    if (!sl.isRegistered<FlutterSecureStorage>()) return;
    final storage = sl<FlutterSecureStorage>();
    if (action == 'clear') {
      await storage.delete(key: _byokGeminiKeyPref);
      if (mounted) {
        setState(() => _hasCustomAiKey = false);
        SnackbarUtils.showInfo(context, 'Personal AI key removed');
      }
    } else if (action == 'save' && rawKey.isNotEmpty) {
      await storage.write(key: _byokGeminiKeyPref, value: rawKey);
      if (mounted) {
        setState(() => _hasCustomAiKey = true);
        SnackbarUtils.showSuccess(
          context,
          'Personal AI key saved in encrypted device storage',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _recipes.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 54,
                endIndent: 14,
                color: palette.divider,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: _recipes[i].accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      _recipes[i].icon,
                      size: 16,
                      color: _recipes[i].accentColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.labelLarge(
                          _recipes[i].title,
                          color: palette.heading,
                          fontWeight: FontWeight.w700,
                        ),
                        AppText.labelSmall(
                          _recipes[i].description,
                          color: palette.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Switch.adaptive(
                    value: _recipes[i].enabled,
                    activeTrackColor: _recipes[i].accentColor,
                    onChanged: (v) => _toggleRecipe(_recipes[i], v),
                  ),
                ],
              ),
            ),
          ],
          Divider(height: 1, color: palette.divider),
          InkWell(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(16),
            ),
            onTap: _openByokDialog,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.key_outlined,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.labelLarge(
                          'Optional Personal AI Key (BYOK)',
                          color: palette.heading,
                          fontWeight: FontWeight.w700,
                        ),
                        AppText.labelSmall(
                          _hasCustomAiKey
                              ? 'Encrypted key stored on this device'
                              : 'Offline-first active (no key required)',
                          color: _hasCustomAiKey
                              ? AppColors.success
                              : palette.caption,
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: palette.caption,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
