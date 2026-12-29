import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/services/screen_security_service.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets_bridge/home_widget_sync_service.dart';
import '../../../../core/widgets/app_premium_hero_card.dart';
import '../../../../core/widgets/app_text.dart';
import '../../../../di/injection_container.dart';
import '../../../command_palette/presentation/widgets/global_command_palette_sheet.dart';
import '../../../money/presentation/pages/money_manager_page.dart';
import '../../../notes/presentation/pages/notes_page.dart';
import '../../../planner/presentation/pages/planner_page.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../quick_capture/presentation/widgets/floating_quick_ball.dart';
import '../../../quick_capture/presentation/widgets/quick_capture_sheet.dart';
import '../../../today_hub/presentation/pages/today_hub_page.dart';
import '../../../vault/presentation/pages/vault_page.dart';
import '../../domain/entities/navigation_tab_entity.dart';
import '../bloc/navigation_bloc.dart';

class _OpenOmnibarIntent extends Intent {
  const _OpenOmnibarIntent();
}

class _OpenQuickCaptureIntent extends Intent {
  const _OpenQuickCaptureIntent();
}

class MainNavigationShell extends StatefulWidget {
  final int initialTabIndex;

  const MainNavigationShell({super.key, this.initialTabIndex = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  static const double _desktopRailBreakpoint = 840.0;

  late final NavigationBloc _navigationBloc;
  late final Set<int> _visitedTabs = {widget.initialTabIndex.clamp(0, 4)};
  StreamSubscription<NotificationActionEvent>? _notifSub;
  StreamSubscription<String>? _widgetActionSub;

  void _syncScreenSecurity(int tabIndex) {
    if (!sl.isRegistered<ScreenSecurityService>()) return;
    unawaited(sl<ScreenSecurityService>().setSecure(tabIndex == 4));
  }

  @override
  void initState() {
    super.initState();
    _navigationBloc = sl<NavigationBloc>();
    final initialTab = widget.initialTabIndex.clamp(0, 4);
    _syncScreenSecurity(initialTab);
    if (widget.initialTabIndex != 0) {
      _navigationBloc.add(SelectNavigationTab(initialTab));
    }
    if (sl.isRegistered<NotificationService>()) {
      _notifSub = sl<NotificationService>().actionStream.listen((event) {
        if (!mounted) return;
        final target = event.targetTabIndex;
        if (event.actionId == NotificationActionIds.logPayment) {
          _navigationBloc.add(const SelectNavigationTab(2));
        } else if (target != null) {
          _navigationBloc.add(SelectNavigationTab(target));
        }
      });
    }
    if (sl.isRegistered<HomeWidgetSyncService>()) {
      final widgetSync = sl<HomeWidgetSyncService>();
      widgetSync.startListening();
      _widgetActionSub = widgetSync.launchActions.listen(_routeWidgetAction);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_handlePendingWidgetAction(widgetSync));
      });
    }
  }

  Future<void> _handlePendingWidgetAction(
    HomeWidgetSyncService widgetSync,
  ) async {
    final action = await widgetSync.consumeLaunchAction();
    if (!mounted || action == null) return;
    _routeWidgetAction(action);
  }

  void _routeWidgetAction(String action) {
    if (!mounted) return;
    switch (action) {
      case 'capture':
        unawaited(_openQuickCapture(context, QuickCaptureMode.text));
        break;
      case 'planner':
        _navigationBloc.add(const SelectNavigationTab(1));
        break;
      case 'money':
        _navigationBloc.add(const SelectNavigationTab(2));
        break;
      case 'notes':
        _navigationBloc.add(const SelectNavigationTab(3));
        break;
      case 'vault':
        _navigationBloc.add(const SelectNavigationTab(4));
        break;
      case 'today':
        _navigationBloc.add(const SelectNavigationTab(0));
        break;
    }
  }

  @override
  void dispose() {
    if (sl.isRegistered<ScreenSecurityService>()) {
      unawaited(sl<ScreenSecurityService>().setSecure(false));
    }
    _notifSub?.cancel();
    _widgetActionSub?.cancel();
    _navigationBloc.close();
    super.dispose();
  }

  Future<void> _openQuickCapture(
    BuildContext context,
    QuickCaptureMode mode,
  ) async {
    unawaited(HapticFeedback.selectionClick());
    final result = await QuickCaptureSheet.show(context, mode: mode);
    if (!mounted) return;
    _navigationBloc.add(const RefreshCapturedModules());
    if (result != null && context.mounted) {
      SnackbarUtils.showAction(
        context,
        message: '${StringConstants.quickCaptureSavedPrefix} ${result.summary}',
        actionLabel: StringConstants.viewAction,
        onAction: () =>
            _navigationBloc.add(SelectNavigationTab(result.targetTabIndex)),
      );
    }
  }

  Future<void> _openCommandPalette(BuildContext context) async {
    await GlobalCommandPaletteSheet.show(
      context,
      onNavigateTab: (index) => _navigationBloc.add(SelectNavigationTab(index)),
      onOpenQuickCapture: (mode) => _openQuickCapture(context, mode),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final viewport = MediaQuery.sizeOf(context);
    // Keep BottomNavigationBar on portrait phone viewports (even high-px test
    // harnesses like 1080×1920@1x); switch to NavigationRail on tablets/desktop.
    final useRail =
        viewport.width >= _desktopRailBreakpoint &&
        viewport.aspectRatio >= 0.75;

    return BlocProvider<NavigationBloc>.value(
      value: _navigationBloc,
      child: BlocConsumer<NavigationBloc, NavigationState>(
        listenWhen: (prev, curr) => prev.currentIndex != curr.currentIndex,
        listener: (context, navState) =>
            _syncScreenSecurity(navState.currentIndex),
        builder: (context, navState) {
          final gen = navState.captureRefreshGeneration;
          final currentIndex = navState.currentIndex;
          final isInMoneyMode = navState.isInMoneyMode;
          _visitedTabs.add(currentIndex);

          final pages = <Widget>[
            RepaintBoundary(
              child: TodayHubPage(
                key: ValueKey('today_$gen'),
                onNavigateToTab: (index) =>
                    _navigationBloc.add(SelectNavigationTab(index)),
                onOpenQuickCapture: (mode) => _openQuickCapture(context, mode),
              ),
            ),
            RepaintBoundary(
              child: _visitedTabs.contains(1)
                  ? PlannerPage(key: ValueKey('planner_$gen'))
                  : const SizedBox.shrink(),
            ),
            RepaintBoundary(
              child: _visitedTabs.contains(2)
                  ? MoneyManagerPage(
                      key: ValueKey('money_$gen'),
                      onExitMoney: () =>
                          _navigationBloc.add(const ExitMoneyNavigationMode()),
                    )
                  : const SizedBox.shrink(),
            ),
            RepaintBoundary(
              child: _visitedTabs.contains(3)
                  ? NotesPage(key: ValueKey('notes_$gen'))
                  : const SizedBox.shrink(),
            ),
            RepaintBoundary(
              child: _visitedTabs.contains(4)
                  ? const VaultPage(manageScreenSecurity: false)
                  : const SizedBox.shrink(),
            ),
          ];

          final contentStack = Stack(
            children: [
              IndexedStack(index: currentIndex, children: pages),
              if (!isInMoneyMode)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: useRail
                      ? 0
                      : MediaQuery.paddingOf(context).bottom + 84,
                  child: RepaintBoundary(
                    child: BlocBuilder<ProfileBloc, ProfileState>(
                      bloc: sl.isRegistered<ProfileBloc>()
                          ? sl<ProfileBloc>()
                          : null,
                      buildWhen: (prev, curr) =>
                          prev.profile.showFloatingQuickBall !=
                          curr.profile.showFloatingQuickBall,
                      builder: (context, profileState) {
                        if (!profileState.profile.showFloatingQuickBall) {
                          return const SizedBox.shrink();
                        }
                        return FloatingQuickBall(
                          onSelectMode: (mode) =>
                              _openQuickCapture(context, mode),
                          onOpenSpotlight: () => _openCommandPalette(context),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );

          final scaffold = Scaffold(
            backgroundColor: palette.scaffold,
            extendBody: !useRail && !isInMoneyMode,
            body: useRail && !isInMoneyMode
                ? Row(
                    children: [
                      NavigationRail(
                        key: const ValueKey('desktop_navigation_rail'),
                        selectedIndex: currentIndex,
                        onDestinationSelected: (index) {
                          unawaited(HapticFeedback.selectionClick());
                          _navigationBloc.add(SelectNavigationTab(index));
                        },
                        backgroundColor: palette.card,
                        labelType: NavigationRailLabelType.all,
                        selectedIconTheme: IconThemeData(
                          color: NavigationTabEntity.activeColorFor(
                            currentIndex,
                          ),
                        ),
                        unselectedIconTheme: IconThemeData(
                          color: palette.caption,
                        ),
                        selectedLabelTextStyle: context.text.labelSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: NavigationTabEntity.activeColorFor(
                                currentIndex,
                              ),
                            ),
                        unselectedLabelTextStyle: context.text.labelSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: palette.caption,
                            ),
                        indicatorColor: NavigationTabEntity.activeColorFor(
                          currentIndex,
                        ).withValues(alpha: 0.14),
                        trailing: Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: IconButton(
                                tooltip: 'Search (Ctrl+K)',
                                onPressed: () => _openCommandPalette(context),
                                icon: Icon(
                                  Icons.search_rounded,
                                  color: palette.caption,
                                ),
                              ),
                            ),
                          ),
                        ),
                        destinations: NavigationTabEntity.tabs
                            .map(
                              (tab) => NavigationRailDestination(
                                icon: Icon(tab.icon),
                                selectedIcon: Icon(tab.activeIcon),
                                label: AppText(tab.label),
                              ),
                            )
                            .toList(),
                      ),
                      VerticalDivider(width: 1, color: palette.divider),
                      Expanded(child: contentStack),
                    ],
                  )
                : contentStack,
            bottomNavigationBar: isInMoneyMode || useRail
                ? null
                : AppFloatingGlassDock(
                    accentBorderColor: NavigationTabEntity.activeColorFor(
                      currentIndex,
                    ),
                    child: BottomNavigationBar(
                      key: const ValueKey('main_bottom_nav_bar'),
                      currentIndex: currentIndex,
                      onTap: (index) {
                        unawaited(HapticFeedback.selectionClick());
                        _navigationBloc.add(SelectNavigationTab(index));
                      },
                      type: BottomNavigationBarType.fixed,
                      elevation: 0,
                      backgroundColor: AppColors.transparent,
                      selectedItemColor: NavigationTabEntity.activeColorFor(
                        currentIndex,
                      ),
                      unselectedItemColor: palette.caption,
                      selectedLabelStyle: context.text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 11,
                      ),
                      unselectedLabelStyle: context.text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                      ),
                      items: NavigationTabEntity.tabs.map((tab) {
                        final activeColor = NavigationTabEntity.activeColorFor(
                          tab.index,
                        );
                        return BottomNavigationBarItem(
                          icon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Icon(tab.icon, size: 22),
                          ),
                          activeIcon: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: activeColor.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              tab.activeIcon,
                              size: 22,
                              color: activeColor,
                            ),
                          ),
                          label: tab.label,
                        );
                      }).toList(),
                    ),
                  ),
          );

          return Shortcuts(
            shortcuts: const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.keyK, control: true):
                  _OpenOmnibarIntent(),
              SingleActivator(LogicalKeyboardKey.keyK, meta: true):
                  _OpenOmnibarIntent(),
              SingleActivator(LogicalKeyboardKey.keyN, control: true):
                  _OpenQuickCaptureIntent(),
              SingleActivator(LogicalKeyboardKey.keyN, meta: true):
                  _OpenQuickCaptureIntent(),
            },
            child: Actions(
              actions: <Type, Action<Intent>>{
                _OpenOmnibarIntent: CallbackAction<_OpenOmnibarIntent>(
                  onInvoke: (_) {
                    unawaited(_openCommandPalette(context));
                    return null;
                  },
                ),
                _OpenQuickCaptureIntent:
                    CallbackAction<_OpenQuickCaptureIntent>(
                      onInvoke: (_) {
                        unawaited(
                          _openQuickCapture(context, QuickCaptureMode.text),
                        );
                        return null;
                      },
                    ),
              },
              child: Focus(autofocus: false, child: scaffold),
            ),
          );
        },
      ),
    );
  }
}
