import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_bento_card.dart';
import '../../../../core/widgets/app_cross_link_chip.dart';
import '../../../../core/widgets/app_inset_group.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../../../core/widgets/app_pulse_gauge.dart';
import '../../../../core/widgets/app_shimmer_loader.dart';
import '../../../../core/widgets/app_swipe_action_row.dart';
import '../../../../core/widgets/feature_scaffold.dart';
import '../../../../core/widgets/habit_bubble_widget.dart';
import '../../../../core/widgets/horizontal_fade_strip.dart';
import '../../../../core/widgets/staggered_fade_slide.dart';
import '../../../quick_capture/presentation/widgets/quick_capture_sheet.dart';
import '../../../../core/widgets/safe_spend_meter_widget.dart';
import '../../../../di/injection_container.dart';
import '../../../command_palette/presentation/widgets/global_command_palette_sheet.dart';
import '../../../money/domain/entities/money_category.dart';
import '../../../money/domain/entities/subscription_entity.dart';
import '../../../money/domain/usecases/get_transactions_and_budget_usecase.dart';
import '../../../money/domain/usecases/manage_subscriptions_and_ious_usecase.dart';
import '../../../money/domain/usecases/manage_transactions_usecase.dart';
import '../../../navigation/presentation/widgets/os_quick_launch_dock.dart';
import '../../../planner/domain/entities/planner_item_entity.dart';
import '../../../planner/domain/usecases/get_planner_items_usecase.dart';
import '../../../planner/domain/usecases/manage_planner_items_usecase.dart';
import '../../../profile/domain/entities/user_profile_entity.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/widgets/profile_settings_sheet.dart';
import '../../../profile/presentation/widgets/user_avatar_widget.dart';
import '../../../vault/domain/entities/vault_item_entity.dart';
import '../../../vault/domain/usecases/get_vault_items_usecase.dart';
import '../../domain/entities/habit_entity.dart';
import '../../domain/entities/timeline_item_entity.dart';
import '../../domain/services/life_pulse_engine.dart';
import '../bloc/today_hub_bloc.dart';
import '../widgets/audio_briefing_sheet.dart';
import '../widgets/context_bundle_sheet.dart';
import '../widgets/evening_wrap_up_sheet.dart';
import '../widgets/habit_detail_sheet.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/manage_habits_sheet.dart';
import '../widgets/morning_kickoff_sheet.dart';
import '../widgets/routine_stack_player_sheet.dart';
import '../widgets/timeline_editor_sheet.dart';
import '../widgets/weekly_review_sheet.dart';

class TodayHubPage extends StatelessWidget {
  final ValueChanged<int>? onNavigateToTab;
  final ValueChanged<QuickCaptureMode>? onOpenQuickCapture;

  const TodayHubPage({
    super.key,
    this.onNavigateToTab,
    this.onOpenQuickCapture,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TodayHubBloc>()..add(const LoadTodayHub()),
      child: _TodayHubView(
        onNavigateToTab: onNavigateToTab,
        onOpenQuickCapture: onOpenQuickCapture,
      ),
    );
  }
}

class _TodayHubView extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  final ValueChanged<QuickCaptureMode>? onOpenQuickCapture;

  const _TodayHubView({this.onNavigateToTab, this.onOpenQuickCapture});

  @override
  State<_TodayHubView> createState() => _TodayHubViewState();
}

class _CrossModuleSnapshot {
  final DailySpendSnapshot? spend;
  final List<PlannerItemEntity> todayTasks;
  final List<SubscriptionEntity> subscriptions;
  final List<VaultDocumentEntity> vaultDocuments;

  const _CrossModuleSnapshot({
    this.spend,
    this.todayTasks = const [],
    this.subscriptions = const [],
    this.vaultDocuments = const [],
  });
}

class _TodayHubViewState extends State<_TodayHubView> {
  static const LifePulseEngine _pulseEngine = LifePulseEngine();
  static final DateFormat _headerDateFormat = DateFormat('EEEE, d MMMM');
  Future<_CrossModuleSnapshot>? _crossFuture;
  StreamSubscription<WorkspaceSyncEvent>? _syncSub;
  bool _showSafeSpendDetail = false;

  @override
  void initState() {
    super.initState();
    _refreshSpend();
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      _syncSub = sl<WorkspaceSyncBus>().stream.listen((event) {
        if (!mounted) return;
        if (event.affectsAny(const {
          WorkspaceDomain.money,
          WorkspaceDomain.planner,
          WorkspaceDomain.vault,
          WorkspaceDomain.habits,
          WorkspaceDomain.timeline,
        })) {
          setState(_refreshSpend);
        }
      });
    }
  }

  @override
  void dispose() {
    _syncSub?.cancel();
    super.dispose();
  }

  void _refreshSpend() {
    _crossFuture = _loadCrossModuleSnapshot();
  }

  Future<_CrossModuleSnapshot> _loadCrossModuleSnapshot() async {
    final todayIso = DateTime.now().toIso8601String().substring(0, 10);

    final spendFuture = sl.isRegistered<GetDailySpendSnapshotUseCase>()
        ? sl<GetDailySpendSnapshotUseCase>()()
              .then<DailySpendSnapshot?>((v) => v)
              .catchError((_) => null)
        : Future<DailySpendSnapshot?>.value(null);

    final plannerFuture = sl.isRegistered<GetPlannerItemsUseCase>()
        ? sl<GetPlannerItemsUseCase>()(
            'all',
          ).catchError((_) => const <PlannerItemEntity>[])
        : Future<List<PlannerItemEntity>>.value(const <PlannerItemEntity>[]);

    final subsFuture = sl.isRegistered<GetSubscriptionsUseCase>()
        ? sl<GetSubscriptionsUseCase>()().catchError(
            (_) => const <SubscriptionEntity>[],
          )
        : Future<List<SubscriptionEntity>>.value(const <SubscriptionEntity>[]);

    final docsFuture = sl.isRegistered<GetVaultDocumentsUseCase>()
        ? sl<GetVaultDocumentsUseCase>()().catchError(
            (_) => const <VaultDocumentEntity>[],
          )
        : Future<List<VaultDocumentEntity>>.value(
            const <VaultDocumentEntity>[],
          );

    final results = await Future.wait<Object?>([
      spendFuture,
      plannerFuture,
      subsFuture,
      docsFuture,
    ]);

    final spend = results[0] as DailySpendSnapshot?;
    final allList = results[1] as List<PlannerItemEntity>;
    final subs = results[2] as List<SubscriptionEntity>;
    final docs = results[3] as List<VaultDocumentEntity>;

    final overdue = <PlannerItemEntity>[];
    final todayList = <PlannerItemEntity>[];
    for (final item in allList) {
      if (!item.isDone && item.date.compareTo(todayIso) < 0) {
        overdue.add(item);
      } else if (item.date == todayIso) {
        todayList.add(item);
      }
    }
    final seenIds = <int>{};
    final tasks = [
      ...overdue,
      ...todayList,
    ].where((item) => seenIds.add(item.id)).toList();

    return _CrossModuleSnapshot(
      spend: spend,
      todayTasks: tasks,
      subscriptions: subs,
      vaultDocuments: docs,
    );
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _playAudioBriefing(
    BuildContext context, {
    required UserProfileEntity profile,
    List<HabitEntity>? habits,
    List<TimelineItemEntity>? timelineItems,
    DailySpendSnapshot? spendSnapshot,
  }) {
    if (profile.enableHapticFeedback) {
      HapticFeedback.lightImpact();
    }
    AudioBriefingSheet.show(
      context,
      userName: profile.displayName,
      autoPlay: profile.autoPlayAudioBriefing,
      habits: habits,
      timelineItems: timelineItems,
      spendSnapshot: spendSnapshot,
    );
  }

  Widget _buildWithProfile(BuildContext context, UserProfileEntity profile) {
    final formattedDate = _headerDateFormat.format(DateTime.now());

    return BlocBuilder<TodayHubBloc, TodayHubState>(
      builder: (context, state) {
        return FutureBuilder<_CrossModuleSnapshot>(
          future: _crossFuture,
          builder: (context, snapshot) {
            final cross = snapshot.data ?? const _CrossModuleSnapshot();
            final spend = cross.spend;
            final spentToday = spend?.spentToday ?? 0.0;
            final safeDailyLimit = (spend != null && spend.dailySafeLimit > 0)
                ? spend.dailySafeLimit
                : 1500.0;
            final daysRemaining = spend?.daysRemaining ?? 15;
            final monthlyBudget = spend?.monthlyBudget ?? 40000.0;
            final remainingSafe = (safeDailyLimit - spentToday).clamp(
              0.0,
              safeDailyLimit,
            );

            final habitsDone = state is TodayHubLoaded
                ? state.completedHabits
                : 0;
            final habitsTotal = state is TodayHubLoaded
                ? state.habits.length
                : 0;
            final pendingTasks = state is TodayHubLoaded
                ? state.timelineItems.where((t) => !t.isDone).length
                : 0;

            final tintBg = AppColors.primary.withValues(
              alpha: context.palette.isDark ? 0.22 : 0.10,
            );

            return FeatureScaffold(
              title: '${_getTimeGreeting()}, ${profile.displayName}',
              subtitle: formattedDate,
              onTitleTap: () => ProfileSettingsSheet.show(context),
              actionsEndPadding: AppSpacing.pageGutter,
              leading: Tooltip(
                message: StringConstants.profileTooltip,
                child: UserAvatarWidget(
                  key: const ValueKey('today_profile_avatar_button'),
                  profile: profile,
                  size: 36,
                  borderRadius: 11,
                  onTap: () => ProfileSettingsSheet.show(context),
                ),
              ),
              actions: [
                FeatureIconButton(
                  key: const ValueKey('today_spotlight_button'),
                  backgroundColor: tintBg,
                  borderColor: AppColors.transparent,
                  icon: Icons.search_rounded,
                  tooltip: StringConstants.spotlightSearchTooltip,
                  color: AppColors.primary,
                  onPressed: () => GlobalCommandPaletteSheet.show(
                    context,
                    onNavigateTab: (idx) => widget.onNavigateToTab?.call(idx),
                    onOpenQuickCapture: (mode) {
                      if (widget.onOpenQuickCapture != null) {
                        widget.onOpenQuickCapture!(mode);
                      } else {
                        QuickCaptureSheet.show(context, mode: mode);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FeatureIconButton(
                  key: const ValueKey('today_context_mode_button'),
                  icon: Icons.layers_rounded,
                  backgroundColor: tintBg,
                  borderColor: AppColors.transparent,
                  tooltip: 'Context Mode (@Market, @Office, @Home)',
                  color: AppColors.primary,
                  onPressed: () => ContextBundleSheet.show(context),
                ),
                const SizedBox(width: 8),
                FeatureIconButton(
                  icon: Icons.volume_up_rounded,
                  backgroundColor: tintBg,
                  borderColor: AppColors.transparent,
                  tooltip: StringConstants.playBriefing,
                  color: AppColors.primary,
                  onPressed: () => _playAudioBriefing(
                    context,
                    profile: profile,
                    habits: state is TodayHubLoaded ? state.habits : null,
                    timelineItems: state is TodayHubLoaded
                        ? state.timelineItems
                        : null,
                    spendSnapshot: spend,
                  ),
                ),
              ],
              status: switch (state) {
                TodayHubLoading() || TodayHubInitial() => FeatureStatus.loading,
                TodayHubError() => FeatureStatus.error,
                TodayHubLoaded() => FeatureStatus.content,
                _ => FeatureStatus.loading,
              },
              errorMessage: state is TodayHubError ? state.message : null,
              onRetry: () {
                setState(_refreshSpend);
                context.read<TodayHubBloc>().add(const LoadTodayHub());
              },
              loading: const _TodayHubLoadingView(),
              builder: (context) {
                final loaded = state as TodayHubLoaded;
                final totalTimeline = loaded.timelineItems.length;
                final doneTimeline = totalTimeline - pendingTasks;
                final totalItems = habitsTotal + totalTimeline;
                final completedItems = habitsDone + doneTimeline;
                final progress = totalItems > 0
                    ? (completedItems / totalItems).clamp(0.0, 1.0)
                    : 0.0;
                final pulse = _pulseEngine.compute(
                  habits: loaded.habits,
                  timelineItems: loaded.timelineItems,
                  todayPlannerItems: cross.todayTasks,
                  spend: spend,
                  subscriptions: cross.subscriptions,
                  vaultDocuments: cross.vaultDocuments,
                );

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    setState(_refreshSpend);
                    context.read<TodayHubBloc>().add(const LoadTodayHub());
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 760;

                      final habitsSection = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HabitsSectionHeader(
                            completedCount: habitsDone,
                            totalCount: habitsTotal,
                            onAddHabit: () {
                              final bloc = context.read<TodayHubBloc>();
                              HabitEditorSheet.show(
                                context,
                                onSave: (habit) => bloc.add(AddHabit(habit)),
                              );
                            },
                            onManageHabits: () =>
                                ManageHabitsSheet.show(context),
                          ),
                          const SizedBox(height: 10),
                          _HabitsManagementCard(state: loaded),
                        ],
                      );

                      final timelineSection = Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _TimelineSectionHeader(
                            pendingTasks: pendingTasks,
                            totalItems: loaded.timelineItems.length,
                            onAddTask: () {
                              final bloc = context.read<TodayHubBloc>();
                              TimelineEditorSheet.show(
                                context,
                                onSave: (item) =>
                                    bloc.add(AddTimelineItem(item)),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          _TimelineUnifiedCard(items: loaded.timelineItems),
                          if (pulse.crossModuleSignals.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _CrossModuleSignalsCard(
                              signals: pulse.crossModuleSignals,
                              onNavigateToTab: widget.onNavigateToTab,
                              onSignalResolved: () => setState(_refreshSpend),
                            ),
                          ],
                        ],
                      );

                      return ListView(
                        scrollCacheExtent: const ScrollCacheExtent.pixels(600),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageGutter,
                          AppSpacing.sm,
                          AppSpacing.pageGutter,
                          110,
                        ),
                        children: [
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1080),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // 1. Unified Momentum & Glance Card (compact hero)
                                  StaggeredFadeSlide(
                                    index: 0,
                                    child: _MomentumSummaryCard(
                                      progress: progress,
                                      habitsDone: habitsDone,
                                      habitsTotal: habitsTotal,
                                      pendingTasks: pendingTasks,
                                      remainingSafe: remainingSafe,
                                      longestStreak: loaded.longestActiveStreak,
                                      shieldsAvailable:
                                          pulse.streakShieldsAvailable,
                                      nextPriorityTask: loaded.timelineItems
                                          .where((t) => !t.isDone)
                                          .firstOrNull,
                                      onStartRoutine: loaded.habits.isEmpty
                                          ? null
                                          : () => RoutineStackPlayerSheet.show(
                                              context,
                                              habits: loaded.habits,
                                              bloc: context
                                                  .read<TodayHubBloc>(),
                                              shieldsAvailable:
                                                  pulse.streakShieldsAvailable,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // 1b. Above-the-Fold Time-Aware Ritual Strip
                                  _DailyRitualStrip(
                                    isEvening: DateTime.now().hour >= 17,
                                    showEveningOption:
                                        profile.showEveningWrapUpCard,
                                    onMorningKickoff: () =>
                                        MorningKickoffSheet.show(
                                          context,
                                          safeDailyLimit: safeDailyLimit,
                                          onCompleted: () =>
                                              setState(_refreshSpend),
                                        ),
                                    onEveningWrapUp: () =>
                                        EveningWrapUpSheet.show(
                                          context,
                                          spentToday: spentToday,
                                          safeDailyLimit: safeDailyLimit,
                                        ),
                                    onWeeklyReview: () =>
                                        WeeklyReviewSheet.show(context),
                                  ),
                                  const SizedBox(height: AppSpacing.lg),

                                  // 2. Habits & Timeline immediately above the fold
                                  if (isWide)
                                    StaggeredFadeSlide(
                                      index: 1,
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(child: habitsSection),
                                          const SizedBox(width: AppSpacing.lg),
                                          Expanded(child: timelineSection),
                                        ],
                                      ),
                                    )
                                  else ...[
                                    StaggeredFadeSlide(
                                      index: 1,
                                      child: habitsSection,
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    StaggeredFadeSlide(
                                      index: 2,
                                      child: timelineSection,
                                    ),
                                  ],
                                  const SizedBox(height: AppSpacing.lg),

                                  // 3. Unified Daily Overview & Briefing Inset Group
                                  _DailyOverviewInsetGroup(
                                    pulse: pulse,
                                    hideDuplicateSignal:
                                        pulse.crossModuleSignals.isNotEmpty,
                                    showAudioBrief: profile.showAudioBriefCard,
                                    showSafeSpend: profile.showSafeSpendCard,
                                    safeSpendExpanded: _showSafeSpendDetail,
                                    habitsDone: habitsDone,
                                    habitsTotal: habitsTotal,
                                    pendingTasks: pendingTasks,
                                    spentToday: spentToday,
                                    safeDailyLimit: safeDailyLimit,
                                    remainingSafe: remainingSafe,
                                    daysRemaining: daysRemaining,
                                    monthlyBudget: monthlyBudget,
                                    onPlayAudioBrief: () => _playAudioBriefing(
                                      context,
                                      profile: profile,
                                      habits: loaded.habits,
                                      timelineItems: loaded.timelineItems,
                                      spendSnapshot: spend,
                                    ),
                                    onToggleSafeSpend: () => setState(
                                      () => _showSafeSpendDetail =
                                          !_showSafeSpendDetail,
                                    ),
                                    onPlayRoutine: () =>
                                        RoutineStackPlayerSheet.show(
                                          context,
                                          habits: loaded.habits,
                                          bloc: context.read<TodayHubBloc>(),
                                          shieldsAvailable:
                                              pulse.streakShieldsAvailable,
                                        ),
                                    onOpenContext: () =>
                                        ContextBundleSheet.show(context),
                                    onNavigateTab: (tabIndex) =>
                                        widget.onNavigateToTab?.call(tabIndex),
                                  ),
                                  const SizedBox(height: AppSpacing.md),

                                  // 4. Cross-Module Quick-Launch OS Dock
                                  if (profile.showQuickLaunchDock)
                                    OsQuickLaunchDock(
                                      onOpenSpotlight: () =>
                                          GlobalCommandPaletteSheet.show(
                                            context,
                                            onNavigateTab: (idx) => widget
                                                .onNavigateToTab
                                                ?.call(idx),
                                            onOpenQuickCapture: (mode) {
                                              if (widget.onOpenQuickCapture !=
                                                  null) {
                                                widget.onOpenQuickCapture!(
                                                  mode,
                                                );
                                              } else {
                                                QuickCaptureSheet.show(
                                                  context,
                                                  mode: mode,
                                                );
                                              }
                                            },
                                          ),
                                      onNavigateTab: (idx) =>
                                          widget.onNavigateToTab?.call(idx),
                                      onQuickCapture: (mode) {
                                        if (widget.onOpenQuickCapture != null) {
                                          widget.onOpenQuickCapture!(mode);
                                        } else {
                                          QuickCaptureSheet.show(
                                            context,
                                            mode: mode,
                                          );
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!sl.isRegistered<ProfileBloc>()) {
      return _buildWithProfile(context, const UserProfileEntity());
    }
    return BlocBuilder<ProfileBloc, ProfileState>(
      bloc: sl<ProfileBloc>(),
      builder: (context, profileState) =>
          _buildWithProfile(context, profileState.profile),
    );
  }
}

// ============================================================================
// HABITS & MICRO-ROUTINES SECTION HEADER + INTERACTIVE CARD
// ============================================================================
class _HabitsSectionHeader extends StatelessWidget {
  final int completedCount;
  final int totalCount;
  final VoidCallback onAddHabit;
  final VoidCallback onManageHabits;

  const _HabitsSectionHeader({
    required this.completedCount,
    required this.totalCount,
    required this.onAddHabit,
    required this.onManageHabits,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Row(
      children: [
        Expanded(
          child: AppText(
            StringConstants.habitsAndRoutines,
            softWrap: true,
            style: text.titleMedium?.copyWith(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: palette.heading,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Tooltip(
          message: 'Manage Habits & Routines',
          child: InkWell(
            onTap: onManageHabits,
            borderRadius: BorderRadius.circular(9),
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: palette.surfaceMuted,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(Icons.tune_rounded, size: 15, color: palette.heading),
            ),
          ),
        ),
        const SizedBox(width: 6),
        InkWell(
          onTap: onAddHabit,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 15,
                  color: AppColors.textWhite,
                ),
                const SizedBox(width: 3),
                AppText(
                  'Add',
                  style: text.labelSmall?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textWhite,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HabitsManagementCard extends StatefulWidget {
  final TodayHubLoaded state;

  const _HabitsManagementCard({required this.state});

  @override
  State<_HabitsManagementCard> createState() => _HabitsManagementCardState();
}

class _HabitsManagementCardState extends State<_HabitsManagementCard> {
  bool _showAllHabits = false;

  List<bool> _computeRecentWeekDots(HabitEntity habit) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return List.generate(7, (i) {
      final d = today.subtract(Duration(days: 6 - i));
      return habit.isCompletedOn(d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final palette = context.palette;
    final text = context.text;
    final categories = state.availableCategories;
    final filteredHabits = state.filteredHabits;
    final visibleHabits = _showAllHabits
        ? filteredHabits
        : filteredHabits.take(5).toList();
    final hiddenHabitsCount = filteredHabits.length - 5;
    final weeklyPct = (state.overallWeeklyConsistency * 100).round();

    return FeatureCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Category Filter & Consistency Sub-Bar
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: palette.surfaceMuted.withValues(
                alpha: palette.isDark ? 0.45 : 0.65,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(17),
              ),
              border: Border(
                bottom: BorderSide(color: palette.divider, width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.insights_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: AppText(
                        '$weeklyPct% consistency, Best ${state.longestActiveStreak}d',
                        softWrap: true,
                        style: text.labelSmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: palette.body,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    _CountPill(
                      text:
                          '${state.completedHabits}/${state.habits.length} done',
                      color: AppColors.primary,
                    ),
                    if (state.skippedHabits > 0) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: AppText(
                          '${state.skippedHabits} skipped',
                          style: text.labelSmall?.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (categories.length > 2) ...[
                  const SizedBox(height: 8),
                  HorizontalFadeStrip(
                    fadeColor: Color.alphaBlend(
                      palette.surfaceMuted.withValues(
                        alpha: palette.isDark ? 0.45 : 0.65,
                      ),
                      palette.card,
                    ),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(right: 16),
                      child: Row(
                        children: categories.map((cat) {
                          final active =
                              state.selectedHabitCategory.toLowerCase() ==
                              cat.toLowerCase();
                          return Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                context.read<TodayHubBloc>().add(
                                  SelectHabitCategory(cat),
                                );
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOutCubic,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.primary
                                      : palette.card,
                                  borderRadius: AppRadius.radiusFull,
                                ),
                                child: AppText(
                                  cat,
                                  style: text.labelSmall?.copyWith(
                                    fontSize: 10.5,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: active
                                        ? AppColors.textWhite
                                        : palette.body,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 2. Habit Rows
          if (filteredHabits.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.lg,
              ),
              child: Center(
                child: Column(
                  children: [
                    AppText(
                      state.habits.isEmpty
                          ? 'No habits configured yet.'
                          : 'No habits in "${state.selectedHabitCategory}".',
                      style: text.bodyMedium?.copyWith(color: palette.caption),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        if (state.habits.isNotEmpty &&
                            state.selectedHabitCategory != 'All') {
                          context.read<TodayHubBloc>().add(
                            const SelectHabitCategory('All'),
                          );
                        } else {
                          final bloc = context.read<TodayHubBloc>();
                          HabitEditorSheet.show(
                            context,
                            onSave: (habit) => bloc.add(AddHabit(habit)),
                          );
                        }
                      },
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: AppText(
                        state.habits.isNotEmpty &&
                                state.selectedHabitCategory != 'All'
                            ? 'Show All Categories'
                            : 'Create First Habit',
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            AnimatedSize(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  for (var i = 0; i < visibleHabits.length; i++) ...[
                    HabitBubbleWidget(
                      title: visibleHabits[i].title,
                      description: visibleHabits[i].description,
                      icon: visibleHabits[i].icon,
                      streakDays: visibleHabits[i].streakDays,
                      isDone: visibleHabits[i].isDoneToday,
                      isSkipped: visibleHabits[i].isSkippedToday,
                      tintColor: visibleHabits[i].color,
                      category: visibleHabits[i].category,
                      scheduleLabel: visibleHabits[i].scheduleLabel,
                      reminderEnabled: visibleHabits[i].reminderEnabled,
                      reminderTime: visibleHabits[i].reminderTime,
                      recentWeekDots: _computeRecentWeekDots(visibleHabits[i]),
                      onTap: () => context.read<TodayHubBloc>().add(
                        ToggleHabit(visibleHabits[i].id),
                      ),
                      onDetailTap: () =>
                          HabitDetailSheet.show(context, visibleHabits[i]),
                    ),
                    if (i < visibleHabits.length - 1)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: AppSpacing.md,
                        endIndent: AppSpacing.md,
                        color: palette.divider,
                      ),
                  ],
                ],
              ),
            ),
            if (filteredHabits.length > 5)
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 0, 6),
                  child: TextButton.icon(
                    onPressed: () =>
                        setState(() => _showAllHabits = !_showAllHabits),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(0, 28),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      _showAllHabits
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 16,
                    ),
                    label: AppText(
                      _showAllHabits
                          ? 'Show less habits'
                          : 'Show more ($hiddenHabitsCount more habits)',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// TIMELINE SECTION HEADER + INTERACTIVE CARD
// ============================================================================
class _TimelineSectionHeader extends StatelessWidget {
  final int pendingTasks;
  final int totalItems;
  final VoidCallback onAddTask;

  const _TimelineSectionHeader({
    required this.pendingTasks,
    required this.totalItems,
    required this.onAddTask,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;

    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppText(
                StringConstants.timelineFeed,
                softWrap: true,
                style: text.titleMedium?.copyWith(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: palette.heading,
                ),
              ),
              _CountPill(
                text: totalItems == 0
                    ? 'Clear'
                    : pendingTasks == 0
                    ? 'All done'
                    : '$pendingTasks remaining',
                color: totalItems == 0
                    ? AppColors.primary
                    : pendingTasks == 0
                    ? AppColors.success
                    : AppColors.moduleTime,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        InkWell(
          onTap: onAddTask,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: AppColors.moduleTime.withValues(
                alpha: palette.isDark ? 0.22 : 0.12,
              ),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 15,
                  color: AppColors.moduleTime,
                ),
                const SizedBox(width: 3),
                AppText(
                  'Task',
                  style: text.labelSmall?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.moduleTime,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// COUNT PILL (used in section headers)
// ============================================================================
class _CountPill extends StatelessWidget {
  final String text;
  final Color color;

  const _CountPill({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = context.palette.isDark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.10),
        borderRadius: AppRadius.radiusFull,
      ),
      child: AppText(
        text,
        style: context.text.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

// ============================================================================
// UNIFIED MOMENTUM & DAILY GLANCE CARD
// ============================================================================
class _MomentumSummaryCard extends StatelessWidget {
  final double progress;
  final int habitsDone;
  final int habitsTotal;
  final int pendingTasks;
  final double remainingSafe;
  final int longestStreak;
  final int shieldsAvailable;
  final TimelineItemEntity? nextPriorityTask;
  final VoidCallback? onStartRoutine;

  const _MomentumSummaryCard({
    required this.progress,
    required this.habitsDone,
    required this.habitsTotal,
    required this.pendingTasks,
    required this.remainingSafe,
    this.longestStreak = 0,
    this.shieldsAvailable = 0,
    this.nextPriorityTask,
    this.onStartRoutine,
  });

  String _getMotivationMessage(int pct) {
    if (pct >= 80) return 'Strong focus today. Nearly at the finish line.';
    if (pct >= 50) return 'Solid momentum. Over halfway through your goals.';
    return 'Steady start. Knock out your next priority task.';
  }

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final pct = (progress * 100).round();
    final next = nextPriorityTask;

    return AppPremiumHeroCard.indigo(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _MomentumRing(progress: progress),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      "Today's momentum",
                      style: text.labelSmall?.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textWhite.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AppText(
                      _getMotivationMessage(pct),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontSize: 16,
                        height: 1.24,
                        letterSpacing: -0.3,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textWhite,
                      ),
                    ),
                    if (longestStreak > 0 || shieldsAvailable > 0) ...[
                      const SizedBox(height: 4),
                      AppText(
                        [
                          if (longestStreak > 0) '${longestStreak}d streak',
                          if (shieldsAvailable > 0)
                            '$shieldsAvailable shield${shieldsAvailable == 1 ? "" : "s"}',
                        ].join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.labelSmall?.copyWith(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryLight,
                        ),
                      ),
                    ],
                    if (next != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 13,
                            color: AppColors.textWhite.withValues(alpha: 0.76),
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: AppText(
                              'Next: ${next.title} (${next.time})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelSmall?.copyWith(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textWhite.withValues(
                                  alpha: 0.84,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (onStartRoutine != null && habitsDone < habitsTotal) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.textWhite.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppColors.textWhite.withValues(alpha: 0.22),
                  ),
                ),
                child: Material(
                  color: AppColors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    key: const ValueKey('hero_start_routine_btn'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: onStartRoutine,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6.5,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow_rounded,
                              size: 15,
                              color: AppColors.textWhite,
                            ),
                            const SizedBox(width: 4),
                            AppText(
                              'Start routine (${habitsTotal - habitsDone} left)',
                              maxLines: 1,
                              style: text.labelSmall?.copyWith(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: AppColors.textWhite.withValues(alpha: 0.14),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HeroMetric(
                    label: 'Habits Done',
                    value: '$habitsDone / $habitsTotal',
                  ),
                ),
                const _HeroMetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    label: 'Tasks Pending',
                    value: '$pendingTasks left',
                  ),
                ),
                const _HeroMetricDivider(),
                Expanded(
                  child: _HeroMetric(
                    label: 'Safe Spend',
                    value: CurrencyUtils.format(remainingSafe, decimals: 0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MomentumRing extends StatelessWidget {
  final double progress;

  const _MomentumRing({required this.progress});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.0, end: progress.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (context, animVal, _) {
          return SizedBox(
            width: 62,
            height: 62,
            child: CustomPaint(
              painter: _MomentumRingGlowPainter(progress: animVal),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: CircularProgressIndicator(
                      value: animVal,
                      strokeWidth: 5.5,
                      backgroundColor: AppColors.textWhite.withValues(
                        alpha: 0.14,
                      ),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.textWhite,
                      ),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  AppText(
                    '${(animVal * 100).round()}%',
                    style: context.text.labelLarge?.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textWhite,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _MomentumRingGlowPainter extends CustomPainter {
  final double progress;

  const _MomentumRingGlowPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.005) return;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5.5;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = 2 * math.pi * progress;

    // Zero-blur layered halo strokes (no per-frame Gaussian blur overhead)
    final outerGlow = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 1.5 * math.pi,
        colors: [
          AppColors.primaryLight,
          AppColors.emeraldGlow,
          AppColors.primaryLight,
        ],
      ).createShader(rect)
      ..color = AppColors.primaryLight.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11.5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, outerGlow);

    final innerGlow = Paint()
      ..color = AppColors.emeraldGlow.withValues(alpha: 0.24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, innerGlow);
  }

  @override
  bool shouldRepaint(covariant _MomentumRingGlowPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: AppText(
              value,
              style: text.titleSmall?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.2,
                color: AppColors.textWhite,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: AppText(
              label,
              style: text.labelSmall?.copyWith(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textWhite.withValues(alpha: 0.76),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroMetricDivider extends StatelessWidget {
  const _HeroMetricDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: AppColors.textWhite.withValues(alpha: 0.22),
    );
  }
}

// ============================================================================
// UNIFIED TIMELINE CARD (Grouped rows with hairlines + Edit/Delete support)
// ============================================================================
class _TimelineUnifiedCard extends StatefulWidget {
  final List<TimelineItemEntity> items;

  const _TimelineUnifiedCard({required this.items});

  @override
  State<_TimelineUnifiedCard> createState() => _TimelineUnifiedCardState();
}

class _TimelineUnifiedCardState extends State<_TimelineUnifiedCard> {
  bool _showAllItems = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = widget.items;

    if (items.isEmpty) {
      return FeatureCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: AppText(
                'No timeline items scheduled for today.',
                style: context.text.bodySmall?.copyWith(color: palette.caption),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () {
                final bloc = context.read<TodayHubBloc>();
                TimelineEditorSheet.show(
                  context,
                  onSave: (item) => bloc.add(AddTimelineItem(item)),
                );
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.add_rounded, size: 15),
              label: const AppText('Add task'),
            ),
          ],
        ),
      );
    }

    final visibleItems = _showAllItems ? items : items.take(5).toList();
    final hiddenCount = items.length - 5;

    return FeatureCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              children: [
                for (var i = 0; i < visibleItems.length; i++) ...[
                  AppSwipeActionRow(
                    rightLabel: visibleItems[i].isDone ? 'Reopen' : 'Complete',
                    rightIcon: visibleItems[i].isDone
                        ? Icons.replay_rounded
                        : Icons.check_circle_outline_rounded,
                    onSwipeRight: () {
                      context.read<TodayHubBloc>().add(
                        ToggleTimelineItem(visibleItems[i].id),
                      );
                    },
                    leftLabel: 'Edit',
                    leftIcon: Icons.edit_outlined,
                    onSwipeLeft: () {
                      final bloc = context.read<TodayHubBloc>();
                      final current = visibleItems[i];
                      TimelineEditorSheet.show(
                        context,
                        existing: current,
                        onSave: (updated) =>
                            bloc.add(UpdateTimelineItem(updated)),
                        onDelete: () =>
                            bloc.add(DeleteTimelineItem(current.id)),
                      );
                    },
                    child: _TimelineRowTile(
                      item: visibleItems[i],
                      onToggle: () {
                        context.read<TodayHubBloc>().add(
                          ToggleTimelineItem(visibleItems[i].id),
                        );
                      },
                      onEdit: () {
                        final bloc = context.read<TodayHubBloc>();
                        final current = visibleItems[i];
                        TimelineEditorSheet.show(
                          context,
                          existing: current,
                          onSave: (updated) =>
                              bloc.add(UpdateTimelineItem(updated)),
                          onDelete: () =>
                              bloc.add(DeleteTimelineItem(current.id)),
                        );
                      },
                    ),
                  ),
                  if (i < visibleItems.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: AppSpacing.md,
                      endIndent: AppSpacing.md,
                      color: palette.divider,
                    ),
                ],
              ],
            ),
          ),
          if (items.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 2),
              child: TextButton.icon(
                onPressed: () => setState(() => _showAllItems = !_showAllItems),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.moduleTime,
                  minimumSize: const Size(0, 28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(
                  _showAllItems
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 16,
                ),
                label: AppText(
                  _showAllItems
                      ? 'Show less'
                      : 'Show more ($hiddenCount more tasks)',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineRowTile extends StatelessWidget {
  final TimelineItemEntity item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  const _TimelineRowTile({
    required this.item,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final tint = item.color;
    final hasAction = !item.isDone && item.action.trim().isNotEmpty;
    final metaStyle = text.labelSmall?.copyWith(
      fontSize: 11,
      height: 1.3,
      letterSpacing: -0.1,
      fontWeight: FontWeight.w500,
      color: palette.caption,
    );

    // Two-line row: title, then `time · category · action` on one meta line.
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onToggle();
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          onEdit();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 11,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Check circle
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: item.isDone
                      ? AppColors.success
                      : AppColors.transparent,
                  border: Border.all(
                    color: item.isDone ? AppColors.success : palette.border,
                    width: 1.5,
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: item.isDone
                      ? const Icon(
                          Icons.check_rounded,
                          key: ValueKey('checked'),
                          size: 14,
                          color: AppColors.textWhite,
                        )
                      : const SizedBox.shrink(key: ValueKey('unchecked')),
                ),
              ),
              const SizedBox(width: 10),

              // 2. Category icon badge
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: palette.isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, size: 17, color: tint),
              ),
              const SizedBox(width: 10),

              // 3. Title + single meta line (time · category · status/action)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        fontSize: 14.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.25,
                        color: item.isDone ? palette.caption : palette.heading,
                        decoration: item.isDone
                            ? TextDecoration.lineThrough
                            : null,
                        decorationColor: palette.caption,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Flexible(
                          child: AppText.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: item.time,
                                  style: metaStyle?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: item.isDone
                                        ? palette.caption
                                        : palette.body,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                TextSpan(text: ', ${item.category}'),
                                if (item.isDone)
                                  TextSpan(
                                    text: ', Done',
                                    style: metaStyle?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.success,
                                    ),
                                  ),
                              ],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: metaStyle,
                          ),
                        ),
                        if (hasAction) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6.5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: tint.withValues(
                                alpha: palette.isDark ? 0.18 : 0.10,
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: AppText(
                              item.action,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelSmall?.copyWith(
                                fontSize: 10,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                color: tint,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),

              // 4. Menu button, centered with row
              IconButton(
                tooltip: 'Edit Task',
                constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onEdit,
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 16,
                  color: palette.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// ABOVE-THE-FOLD TIME-AWARE RITUAL STRIP (Morning / Evening + Weekly Review)
// ============================================================================
class _DailyRitualStrip extends StatelessWidget {
  final bool isEvening;
  final bool showEveningOption;
  final VoidCallback onMorningKickoff;
  final VoidCallback onEveningWrapUp;
  final VoidCallback onWeeklyReview;

  const _DailyRitualStrip({
    required this.isEvening,
    required this.showEveningOption,
    required this.onMorningKickoff,
    required this.onEveningWrapUp,
    required this.onWeeklyReview,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final useEveningPrimary = isEvening && showEveningOption;
    final primaryAccent = useEveningPrimary
        ? AppColors.primary
        : AppColors.moduleTime;

    return FeatureCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: () {
        HapticFeedback.selectionClick();
        if (useEveningPrimary) {
          onEveningWrapUp();
        } else {
          onMorningKickoff();
        }
      },
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: primaryAccent.withValues(
                alpha: palette.isDark ? 0.22 : 0.13,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              useEveningPrimary
                  ? Icons.nights_stay_rounded
                  : Icons.wb_sunny_outlined,
              size: 18,
              color: primaryAccent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.labelLarge(
                  useEveningPrimary ? 'Evening Wrap-Up' : 'Morning Kickoff',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  color: palette.heading,
                ),
                const SizedBox(height: 1),
                AppText.labelSmall(
                  useEveningPrimary
                      ? 'Review day & roll tasks'
                      : 'Set energy & Top 3',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  color: palette.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: AppColors.primary.withValues(
              alpha: palette.isDark ? 0.20 : 0.10,
            ),
            borderRadius: AppRadius.radiusFull,
            child: InkWell(
              borderRadius: AppRadius.radiusFull,
              onTap: () {
                HapticFeedback.selectionClick();
                onWeeklyReview();
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_graph_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 4),
                    AppText.labelSmall(
                      'Weekly',
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (showEveningOption) ...[
            const SizedBox(width: 6),
            Tooltip(
              message: useEveningPrimary
                  ? 'Open Morning Kickoff'
                  : 'Open Evening Wrap-Up',
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (useEveningPrimary) {
                    onMorningKickoff();
                  } else {
                    onEveningWrapUp();
                  }
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: palette.surfaceMuted,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: palette.divider),
                  ),
                  child: Icon(
                    useEveningPrimary
                        ? Icons.wb_sunny_outlined
                        : Icons.nights_stay_outlined,
                    size: 16,
                    color: palette.caption,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// UNIFIED DAILY OVERVIEW & BRIEFING INSET GROUP (Replaces 3 stacked boxes)
// ============================================================================
class _DailyOverviewInsetGroup extends StatelessWidget {
  final LifePulseSnapshot pulse;
  final bool hideDuplicateSignal;
  final bool showAudioBrief;
  final bool showSafeSpend;
  final bool safeSpendExpanded;
  final int habitsDone;
  final int habitsTotal;
  final int pendingTasks;
  final double spentToday;
  final double safeDailyLimit;
  final double remainingSafe;
  final int daysRemaining;
  final double monthlyBudget;
  final VoidCallback onPlayAudioBrief;
  final VoidCallback onToggleSafeSpend;
  final VoidCallback onPlayRoutine;
  final VoidCallback onOpenContext;
  final ValueChanged<int> onNavigateTab;

  const _DailyOverviewInsetGroup({
    required this.pulse,
    required this.hideDuplicateSignal,
    required this.showAudioBrief,
    required this.showSafeSpend,
    required this.safeSpendExpanded,
    required this.habitsDone,
    required this.habitsTotal,
    required this.pendingTasks,
    required this.spentToday,
    required this.safeDailyLimit,
    required this.remainingSafe,
    required this.daysRemaining,
    required this.monthlyBudget,
    required this.onPlayAudioBrief,
    required this.onToggleSafeSpend,
    required this.onPlayRoutine,
    required this.onOpenContext,
    required this.onNavigateTab,
  });

  void _triggerInsightAction(LifePulseActionKind kind) {
    switch (kind) {
      case LifePulseActionKind.playRoutine:
        onPlayRoutine();
      case LifePulseActionKind.openPlanner:
        onNavigateTab(1);
      case LifePulseActionKind.openMoney:
        onNavigateTab(2);
      case LifePulseActionKind.openVault:
        onNavigateTab(4);
      case LifePulseActionKind.openContext:
        onOpenContext();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final primaryInsight = pulse.insights.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppInsetGroup(
          key: const ValueKey('life_pulse_bento_card'),
          children: [
            // Row 1: Compact Daily Life Pulse
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.titleSmall(
                              'Daily Life Pulse',
                              color: palette.heading,
                              fontWeight: FontWeight.w700,
                            ),
                            const SizedBox(height: 2),
                            AppText.labelSmall(
                              pulse.statusHeadline,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              color: palette.caption,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppCrossLinkChip(
                        icon: Icons.layers_outlined,
                        label: 'Context',
                        accentColor: AppColors.moduleNotes,
                        onTap: onOpenContext,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AppPulseGauge(
                        score: pulse.score,
                        segments: pulse.vectors,
                        size: 58,
                        strokeWidth: 5.5,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (
                              var i = 0;
                              i < pulse.vectors.length;
                              i += 2
                            ) ...[
                              if (i > 0) const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: _PulseLegendItem(
                                      segment: pulse.vectors[i],
                                      labelColor: palette.caption,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: i + 1 < pulse.vectors.length
                                        ? _PulseLegendItem(
                                            segment: pulse.vectors[i + 1],
                                            labelColor: palette.caption,
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!hideDuplicateSignal) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: palette.surfaceMuted.withValues(
                          alpha: palette.isDark ? 0.55 : 0.78,
                        ),
                        borderRadius: AppRadius.radiusMd,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            primaryInsight.icon,
                            size: 15,
                            color: primaryInsight.accentColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: AppText.labelSmall(
                              primaryInsight.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              color: palette.heading,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          AppCrossLinkChip(
                            icon: Icons.arrow_forward_rounded,
                            label: primaryInsight.actionLabel,
                            accentColor: primaryInsight.accentColor,
                            emphasized: true,
                            onTap: () => _triggerInsightAction(
                              primaryInsight.actionKind,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Row 2: Today's Audio Brief
            if (showAudioBrief)
              AppInsetRow(
                key: const ValueKey('today_audio_brief_section'),
                icon: Icons.graphic_eq_rounded,
                iconColor: AppColors.primary,
                title: StringConstants.audioBriefSectionTitle,
                subtitle:
                    '$habitsDone/$habitsTotal habits, $pendingTasks tasks left, ${CurrencyUtils.format(remainingSafe, decimals: 0)} safe',
                onTap: onPlayAudioBrief,
                trailing: Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.textWhite,
                    size: 20,
                  ),
                ),
              ),

            // Row 3: Compact Safe-to-Spend Toggle Row
            if (showSafeSpend)
              AppInsetRow(
                icon: Icons.shield_outlined,
                iconColor: AppColors.moduleMoney,
                title: 'Safe-to-Spend Today',
                subtitle:
                    '${CurrencyUtils.format(remainingSafe, decimals: 0)} left, $daysRemaining days remaining',
                onTap: onToggleSafeSpend,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.moduleMoney.withValues(
                          alpha: palette.isDark ? 0.2 : 0.12,
                        ),
                        borderRadius: AppRadius.radiusFull,
                      ),
                      child: AppText(
                        safeSpendExpanded ? 'Hide' : 'Details',
                        style: text.labelSmall?.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.moduleMoney,
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(
                      safeSpendExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: palette.caption,
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (showSafeSpend && safeSpendExpanded) ...[
          const SizedBox(height: 10),
          SafeSpendMeterWidget(
            spentToday: spentToday,
            dailySafeLimit: safeDailyLimit,
            daysRemaining: daysRemaining,
            monthlyBudget: monthlyBudget,
          ),
        ],
      ],
    );
  }
}

class _PulseLegendItem extends StatelessWidget {
  final PulseVectorSegment segment;
  final Color labelColor;

  const _PulseLegendItem({required this.segment, required this.labelColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: segment.color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: AppText.caption(
            segment.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}

class _CrossModuleSignalsCard extends StatelessWidget {
  final List<CrossModuleSignal> signals;
  final ValueChanged<int>? onNavigateToTab;
  final VoidCallback onSignalResolved;

  const _CrossModuleSignalsCard({
    required this.signals,
    required this.onNavigateToTab,
    required this.onSignalResolved,
  });

  Future<void> _completePlannerTask(BuildContext context, int taskId) async {
    if (!sl.isRegistered<TogglePlannerItemUseCase>()) return;
    unawaited(HapticFeedback.lightImpact());
    await sl<TogglePlannerItemUseCase>()(taskId, targetDate: 'all');
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.planner,
      }, origin: 'today_signal');
    }
    onSignalResolved();
  }

  Future<void> _logBillAndComplete(
    BuildContext context,
    CrossModuleSignal signal,
  ) async {
    final amount = signal.detectedBillAmount;
    if (amount == null || amount <= 0) return;
    unawaited(HapticFeedback.mediumImpact());

    if (sl.isRegistered<AddTransactionUseCase>()) {
      await sl<AddTransactionUseCase>()(
        title: signal.title,
        category: MoneyCategory.bills.key,
        amount: amount,
        mode: 'UPI',
        iconCodePoint: MoneyCategory.bills.icon.codePoint,
        type: 'expense',
        date: DateTime.now(),
        note: 'Logged via Today Cross-Module Bill Bridge',
      );
    }
    if (signal.plannerItemId != null &&
        sl.isRegistered<TogglePlannerItemUseCase>()) {
      await sl<TogglePlannerItemUseCase>()(
        signal.plannerItemId!,
        targetDate: 'all',
      );
    }
    if (sl.isRegistered<WorkspaceSyncBus>()) {
      sl<WorkspaceSyncBus>().notify(const {
        WorkspaceDomain.money,
        WorkspaceDomain.planner,
      }, origin: 'today_bill_bridge');
    }
    onSignalResolved();
    if (!context.mounted) return;
    SnackbarUtils.showSuccess(
      context,
      'Paid ${signal.title} (${CurrencyUtils.format(amount, decimals: 0)})',
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return AppBentoCard(
      title: 'Connected signals',
      subtitle: 'Due reminders, upcoming renewals & expiring documents',
      leadingIcon: Icons.hub_outlined,
      accentColor: AppColors.moduleTime,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          for (var i = 0; i < signals.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: signals[i].accentColor.withValues(
                        alpha: palette.isDark ? 0.22 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      signals[i].icon,
                      size: 16,
                      color: signals[i].accentColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.bodySmall(
                          signals[i].title,
                          fontWeight: FontWeight.w600,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: palette.heading,
                        ),
                        AppText.caption(
                          signals[i].subtitle.replaceAll(' · ', ', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: palette.caption,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (signals[i].source == CrossModuleSignalSource.planner &&
                      signals[i].detectedBillAmount != null)
                    AppCrossLinkChip(
                      icon: Icons.payments_outlined,
                      label:
                          'Log ${CurrencyUtils.format(signals[i].detectedBillAmount!, decimals: 0)}',
                      accentColor: AppColors.moduleMoney,
                      emphasized: true,
                      onTap: () => _logBillAndComplete(context, signals[i]),
                    )
                  else if (signals[i].source ==
                          CrossModuleSignalSource.planner &&
                      signals[i].plannerItemId != null)
                    AppCrossLinkChip(
                      icon: Icons.check_rounded,
                      label: 'Complete',
                      accentColor: AppColors.moduleTime,
                      onTap: () => _completePlannerTask(
                        context,
                        signals[i].plannerItemId!,
                      ),
                    )
                  else if (signals[i].source ==
                      CrossModuleSignalSource.subscription)
                    AppCrossLinkChip(
                      icon: Icons.open_in_new_rounded,
                      label: 'Money',
                      accentColor: AppColors.moduleMoney,
                      onTap: () => onNavigateToTab?.call(2),
                    )
                  else
                    AppCrossLinkChip(
                      icon: Icons.shield_outlined,
                      label: 'Vault',
                      accentColor: AppColors.moduleVault,
                      onTap: () => onNavigateToTab?.call(4),
                    ),
                ],
              ),
            ),
            if (i < signals.length - 1)
              Divider(height: 1, color: palette.divider),
          ],
        ],
      ),
    );
  }
}

// ============================================================================
// SHIMMER LOADING STATE
// ============================================================================
class _TodayHubLoadingView extends StatelessWidget {
  const _TodayHubLoadingView();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageGutter,
        AppSpacing.sm,
        AppSpacing.pageGutter,
        80,
      ),
      children: const [
        AppShimmerLoader.card(height: 110),
        SizedBox(height: AppSpacing.md),
        AppShimmerLoader.card(height: 76),
        SizedBox(height: AppSpacing.lg),
        AppShimmerLoader.card(height: 64),
        SizedBox(height: AppSpacing.sm),
        AppShimmerLoader.card(height: 64),
      ],
    );
  }
}
