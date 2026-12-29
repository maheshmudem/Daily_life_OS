import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../../../money/domain/entities/transaction_entity.dart';
import '../../../money/domain/usecases/get_transactions_and_budget_usecase.dart';
import '../../../notes/domain/usecases/manage_notes_usecases.dart';
import '../../../planner/domain/entities/planner_item_entity.dart';
import '../../../planner/domain/usecases/get_planner_items_usecase.dart';
import '../../data/datasources/daily_energy_service.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/services/weekly_life_review_engine.dart';
import '../../domain/usecases/get_habits_usecase.dart';

/// Flagship 4-Slide Cross-Domain Weekly Life Review Deck (Wrapped-style).
///
/// Aggregates Habits, Money, Focus, Tasks & Energy locally with zero cloud calls.
class WeeklyReviewSheet extends StatefulWidget {
  const WeeklyReviewSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.transparent,
      builder: (_) => const WeeklyReviewSheet(),
    );
  }

  @override
  State<WeeklyReviewSheet> createState() => _WeeklyReviewSheetState();
}

class _WeeklyReviewSheetState extends State<WeeklyReviewSheet> {
  static const WeeklyLifeReviewEngine _engine = WeeklyLifeReviewEngine();
  final PageController _pageController = PageController();

  WeeklyLifeReviewSnapshot? _review;
  int _pageIndex = 0;
  bool _savedToNotes = false;

  @override
  void initState() {
    super.initState();
    unawaited(_loadReview());
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadReview() async {
    try {
      final habitsFuture = sl.isRegistered<GetHabitsUseCase>()
          ? sl<GetHabitsUseCase>()().catchError((_) => const <HabitEntity>[])
          : Future.value(const <HabitEntity>[]);
      final txFuture = sl.isRegistered<GetAllTransactionsUseCase>()
          ? sl<GetAllTransactionsUseCase>()().catchError(
              (_) => const <TransactionEntity>[],
            )
          : Future.value(const <TransactionEntity>[]);
      final plannerFuture = sl.isRegistered<GetPlannerItemsUseCase>()
          ? sl<GetPlannerItemsUseCase>()(
              'all',
            ).catchError((_) => const <PlannerItemEntity>[])
          : Future.value(const <PlannerItemEntity>[]);
      final energyFuture = sl.isRegistered<DailyEnergyService>()
          ? sl<DailyEnergyService>()
                .loadRecentLogs(days: 14)
                .catchError((_) => const <DailyEnergyLog>[])
          : Future.value(const <DailyEnergyLog>[]);
      final pomoFuture = sl.isRegistered<AppDatabase>()
          ? sl<AppDatabase>()
                .select(sl<AppDatabase>().pomodoroSessions)
                .get()
                .catchError((_) => const <PomodoroSession>[])
          : Future.value(const <PomodoroSession>[]);

      final results = await Future.wait<Object>([
        habitsFuture,
        txFuture,
        plannerFuture,
        energyFuture,
        pomoFuture,
      ]);

      final snapshot = _engine.compute(
        habits: results[0] as List<HabitEntity>,
        transactions: results[1] as List<TransactionEntity>,
        plannerItems: results[2] as List<PlannerItemEntity>,
        energyLogs: results[3] as List<DailyEnergyLog>,
        pomodoroSessions: results[4] as List<PomodoroSession>,
      );

      if (mounted) setState(() => _review = snapshot);
    } catch (_) {
      if (mounted) {
        setState(
          () => _review = _engine.compute(
            habits: const [],
            transactions: const [],
            plannerItems: const [],
          ),
        );
      }
    }
  }

  Future<void> _saveReviewToNotes() async {
    final review = _review;
    if (review == null || _savedToNotes) return;
    if (!sl.isRegistered<AddNoteUseCase>()) return;
    unawaited(HapticFeedback.mediumImpact());

    await sl<AddNoteUseCase>()(
      title: 'Weekly Review · ${AppDateUtils.formatDate(review.weekEnd)}',
      content: review.toMarkdownNote(),
      colorValue: AppColors.primary.toARGB32(),
      tags: '@WeeklyReview',
    );
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.notes,
      }, origin: 'weekly_review');
    }
    if (!mounted) return;
    setState(() => _savedToNotes = true);
    SnackbarUtils.showSuccess(context, 'Weekly review saved to Notes');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final review = _review;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.84,
      ),
      decoration: BoxDecoration(
        color: palette.scaffold,
        borderRadius: AppRadius.topXxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            decoration: BoxDecoration(
              color: palette.divider,
              borderRadius: AppRadius.radiusFull,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 14, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.titleMedium(
                        'Weekly Life Review',
                        color: palette.heading,
                        fontWeight: FontWeight.w800,
                      ),
                      if (review != null)
                        AppText.labelSmall(
                          '${AppDateUtils.formatDate(review.weekStart)} - ${AppDateUtils.formatDate(review.weekEnd)}',
                          color: palette.caption,
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: palette.caption),
                ),
              ],
            ),
          ),
          // Slide indicator dots
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(4, (i) {
              final active = i == _pageIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: active ? 22 : 7,
                height: 6,
                decoration: BoxDecoration(
                  color: active ? AppColors.primary : palette.divider,
                  borderRadius: AppRadius.radiusFull,
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 365,
            child: review == null
                ? const Center(child: CircularProgressIndicator())
                : PageView(
                    controller: _pageController,
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    children: [
                      RepaintBoundary(child: _buildPulseSlide(review)),
                      RepaintBoundary(child: _buildMoneySlide(review)),
                      RepaintBoundary(child: _buildCrossDomainSlide(review)),
                      RepaintBoundary(child: _buildActionSlide(review)),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
            child: Row(
              children: [
                if (_pageIndex > 0)
                  OutlinedButton(
                    onPressed: () => _pageController.previousPage(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                    ),
                    child: const AppText('Back'),
                  ),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 12,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.radiusMd,
                    ),
                  ),
                  onPressed: () {
                    if (_pageIndex < 3) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                      );
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  child: AppText(_pageIndex < 3 ? 'Next slide' : 'Done'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulseSlide(WeeklyLifeReviewSnapshot r) {
    final text = context.text;
    final delta = r.habitDeltaPct.round();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AppPremiumHeroCard.indigo(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText.labelSmall(
              'Week in Pulse',
              color: AppColors.textWhite.withValues(alpha: 0.72),
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                AppText(
                  '${r.overallScore}',
                  style: text.displaySmall?.copyWith(
                    fontSize: 52,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textWhite,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(width: 6),
                AppText.titleMedium(
                  '/ 100',
                  color: AppColors.textWhite.withValues(alpha: 0.65),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AppText.titleMedium(
              '${r.habitConsistencyPct.round()}% habit consistency this week',
              color: AppColors.textWhite,
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 4),
            AppText.bodySmall(
              delta == 0
                  ? 'Steady pace compared to last week.'
                  : '${delta > 0 ? '+' : ''}$delta% vs prior 7 days.',
              color: AppColors.primaryLight,
            ),
            const Spacer(),
            if (r.strongestHabitTitle != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.10),
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(
                    color: AppColors.textWhite.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.goldMetallic,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AppText.bodySmall(
                        'Strongest anchor: ${r.strongestHabitTitle}',
                        color: AppColors.textWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoneySlide(WeeklyLifeReviewSnapshot r) {
    final text = context.text;
    final topLeak = r.microLeakages.isNotEmpty ? r.microLeakages.first : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: AppPremiumHeroCard.emerald(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText.labelSmall(
              'Money Velocity & Micro-Spend Radar',
              color: AppColors.textWhite.withValues(alpha: 0.72),
              fontWeight: FontWeight.w700,
            ),
            const SizedBox(height: 12),
            AppText(
              CurrencyUtils.format(r.totalSpentWeek, decimals: 0),
              style: text.displaySmall?.copyWith(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: AppColors.textWhite,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            AppText.bodySmall(
              'Spent across the last 7 days',
              color: AppColors.textWhite.withValues(alpha: 0.74),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _DarkMetric(
                    label: 'Weekday avg',
                    value: CurrencyUtils.format(r.weekdayAvgSpend, decimals: 0),
                  ),
                ),
                Expanded(
                  child: _DarkMetric(
                    label: 'Weekend avg',
                    value: CurrencyUtils.format(r.weekendAvgSpend, decimals: 0),
                  ),
                ),
              ],
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.textWhite.withValues(alpha: 0.10),
                borderRadius: AppRadius.radiusMd,
                border: Border.all(
                  color: AppColors.textWhite.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    topLeak != null
                        ? Icons.radar_rounded
                        : Icons.verified_outlined,
                    color: topLeak != null
                        ? AppColors.goldMetallic
                        : AppColors.emeraldGlow,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AppText.bodySmall(
                      topLeak != null
                          ? 'Leakage radar: ${topLeak.transactionCount} small ${topLeak.categoryLabel} spends totaled ${CurrencyUtils.format(topLeak.totalAmount, decimals: 0)}'
                          : 'No micro-spend leakage spikes detected this week.',
                      color: AppColors.textWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCrossDomainSlide(WeeklyLifeReviewSnapshot r) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: AppRadius.radiusXl,
          border: Border.all(color: palette.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: AppRadius.radiusFull,
              ),
              child: const AppText.labelSmall(
                'Cross-Domain Superpower',
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            AppText.titleLarge(
              r.crossDomainHeadline,
              color: palette.heading,
              fontWeight: FontWeight.w800,
            ),
            const SizedBox(height: 8),
            AppText.bodyMedium(r.crossDomainDetail, color: palette.body),
            const Spacer(),
            Divider(color: palette.divider),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.labelSmall('Deep work', color: palette.caption),
                      AppText.titleMedium(
                        '${r.focusMinutesWeek} mins',
                        color: palette.heading,
                        fontWeight: FontWeight.w800,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.labelSmall(
                        'Tasks closed',
                        color: palette.caption,
                      ),
                      AppText.titleMedium(
                        '${r.tasksCompletedWeek} / ${r.tasksTotalWeek}',
                        color: palette.heading,
                        fontWeight: FontWeight.w800,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.labelSmall('Peak day', color: palette.caption),
                      AppText.titleMedium(
                        r.peakFocusDayLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        color: AppColors.moduleTime,
                        fontWeight: FontWeight.w800,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSlide(WeeklyLifeReviewSnapshot r) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: AppRadius.radiusXl,
          border: Border.all(color: palette.divider),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppText.titleMedium(
              'Recommended for Next Week',
              color: palette.heading,
              fontWeight: FontWeight.w800,
            ),
            const SizedBox(height: 12),
            for (final s in r.nextWeekSuggestions) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: palette.surfaceMuted,
                  borderRadius: AppRadius.radiusMd,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AppText.bodySmall(
                        s,
                        color: palette.heading,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: OutlinedButton.icon(
                key: const ValueKey('save_weekly_review_note_btn'),
                onPressed: _savedToNotes ? null : _saveReviewToNotes,
                icon: Icon(
                  _savedToNotes
                      ? Icons.check_rounded
                      : Icons.sticky_note_2_outlined,
                  size: 17,
                ),
                label: AppText(
                  _savedToNotes
                      ? 'Saved to Notes (@WeeklyReview)'
                      : 'Save Weekly Review to Notes',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DarkMetric extends StatelessWidget {
  final String label;
  final String value;

  const _DarkMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.labelSmall(
          label,
          color: AppColors.textWhite.withValues(alpha: 0.68),
        ),
        const SizedBox(height: 2),
        AppText.titleMedium(
          value,
          color: AppColors.textWhite,
          fontWeight: FontWeight.w800,
        ),
      ],
    );
  }
}
