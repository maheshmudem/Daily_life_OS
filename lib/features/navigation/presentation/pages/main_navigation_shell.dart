import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/utils/snackbar_utils.dart';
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

  @override
  void initState() {
    super.initState();
    _navigationBloc = sl<NavigationBloc>();
    if (widget.initialTabIndex != 0) {
      _navigationBloc.add(
        SelectNavigationTab(widget.initialTabIndex.clamp(0, 4)),
      );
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
  }

  @override
  void dispose() {
    _notifSub?.cancel();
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
      child: BlocBuilder<NavigationBloc, NavigationState>(
        builder: (context, navState) {
          final gen = navState.captureRefreshGeneration;
          final currentIndex = navState.currentIndex;
          final isInMoneyMode = navState.isInMoneyMode;
          _visitedTabs.add(currentIndex);

          final pages = <Widget>[
            TodayHubPage(
              key: ValueKey('today_$gen'),
              onNavigateToTab: (index) =>
                  _navigationBloc.add(SelectNavigationTab(index)),
              onOpenQuickCapture: (mode) => _openQuickCapture(context, mode),
            ),
            _visitedTabs.contains(1)
                ? PlannerPage(key: ValueKey('planner_$gen'))
                : const SizedBox.shrink(),
            _visitedTabs.contains(2)
                ? MoneyManagerPage(
                    key: ValueKey('money_$gen'),
                    onExitMoney: () =>
                        _navigationBloc.add(const ExitMoneyNavigationMode()),
                  )
                : const SizedBox.shrink(),
            _visitedTabs.contains(3)
                ? NotesPage(key: ValueKey('notes_$gen'))
                : const SizedBox.shrink(),
            _visitedTabs.contains(4)
                ? const VaultPage()
                : const SizedBox.shrink(),
          ];

          final contentStack = Stack(
            children: [
              RepaintBoundary(
                child: IndexedStack(index: currentIndex, children: pages),
              ),
              if (!isInMoneyMode)
                Positioned.fill(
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
                : Container(
                    decoration: BoxDecoration(
                      color: palette.card,
                      border: Border(top: BorderSide(color: palette.divider)),
                      boxShadow: palette.isDark
                          ? null
                          : [
                              BoxShadow(
                                color: AppColors.black.withValues(alpha: 0.04),
                                blurRadius: 14,
                                offset: const Offset(0, -3),
                              ),
                            ],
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
                      backgroundColor: palette.card,
                      selectedItemColor: NavigationTabEntity.activeColorFor(
                        currentIndex,
                      ),
                      unselectedItemColor: palette.caption,
                      selectedLabelStyle: context.text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      unselectedLabelStyle: context.text.labelSmall?.copyWith(
                        fontWeight: FontWeight.w500,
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
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: activeColor.withValues(alpha: 0.14),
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
