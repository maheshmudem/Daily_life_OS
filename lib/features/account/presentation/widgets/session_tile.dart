import 'package:flutter/material.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/widgets/app_text.dart';
import '../../domain/entities/account_session.dart';

class SessionTile extends StatelessWidget {
  final AccountSession session;
  final bool isBusy;
  final VoidCallback? onRevoke;

  const SessionTile({
    super.key,
    required this.session,
    this.isBusy = false,
    this.onRevoke,
  });

  IconData _platformIcon(String platform) {
    final lower = platform.toLowerCase();
    if (lower.contains('android') || lower.contains('ios')) {
      return Icons.smartphone_rounded;
    }
    if (lower.contains('windows') ||
        lower.contains('mac') ||
        lower.contains('linux')) {
      return Icons.laptop_rounded;
    }
    if (lower.contains('web')) {
      return Icons.language_rounded;
    }
    return Icons.devices_other_rounded;
  }

  String _relativeLastSeen(int lastSeenMs) {
    if (lastSeenMs <= 0) return 'Active recently';
    final diff = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(lastSeenMs),
    );
    if (diff.inMinutes < 2) return 'Active now';
    if (diff.inMinutes < 60) return 'Active ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Active ${diff.inHours}h ago';
    return 'Active ${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(
          color: session.isCurrent
              ? AppColors.primary.withValues(alpha: 0.45)
              : palette.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color:
                  (session.isCurrent
                          ? AppColors.primary
                          : AppColors.moduleNotes)
                      .withValues(alpha: palette.isDark ? 0.18 : 0.10),
              borderRadius: AppRadius.radiusSm,
            ),
            child: Icon(
              _platformIcon(session.platform),
              size: 20,
              color: session.isCurrent
                  ? AppColors.primary
                  : AppColors.moduleNotes,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: AppText(
                        session.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(
                          color: palette.heading,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (session.isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(
                            alpha: palette.isDark ? 0.22 : 0.12,
                          ),
                          borderRadius: AppRadius.radiusFull,
                        ),
                        child: AppText(
                          'This device',
                          style: text.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                AppText(
                  '${session.platform}, ${_relativeLastSeen(session.lastSeenMs)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.caption.copyWith(color: palette.caption),
                ),
              ],
            ),
          ),
          if (!session.isCurrent && onRevoke != null) ...[
            const SizedBox(width: 8),
            TextButton(
              onPressed: isBusy ? null : onRevoke,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 36),
              ),
              child: const AppText('Sign out'),
            ),
          ],
        ],
      ),
    );
  }
}
