import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../sync/workspace_sync_bus.dart';
import '../utils/currency_utils.dart';
import '../../features/money/domain/usecases/get_transactions_and_budget_usecase.dart';
import '../../features/today_hub/domain/usecases/get_habits_usecase.dart';
import '../../features/today_hub/domain/usecases/get_today_timeline_usecase.dart';

/// Immutable snapshot mirrored to native Android AppWidgets (`4x2 Daily Pulse`
/// and `4x1 Quick Capture`).
@immutable
class HomeWidgetSnapshot {
  final int momentumPct;
  final int habitsDone;
  final int habitsTotal;
  final String safeSpendLabel;
  final String nextTaskTitle;
  final String nextTaskTime;

  const HomeWidgetSnapshot({
    required this.momentumPct,
    required this.habitsDone,
    required this.habitsTotal,
    required this.safeSpendLabel,
    required this.nextTaskTitle,
    required this.nextTaskTime,
  });

  Map<String, Object> toChannelMap() => {
    'momentumPct': momentumPct,
    'habitsDone': habitsDone,
    'habitsTotal': habitsTotal,
    'safeSpendLabel': safeSpendLabel,
    'nextTaskTitle': nextTaskTitle,
    'nextTaskTime': nextTaskTime,
  };
}

/// Bridges Flutter state to native Android Home Screen Widgets and Launcher
/// Shortcuts via [MethodChannel] (`com.dailylifeos.app/home_widget`).
///
/// Completely safe no-op on Web, Desktop, and headless widget tests.
class HomeWidgetSyncService {
  static const MethodChannel _channel = MethodChannel(
    'com.dailylifeos.app/home_widget',
  );

  final GetHabitsUseCase? getHabits;
  final GetTodayTimelineUseCase? getTimeline;
  final GetDailySpendSnapshotUseCase? getSpend;
  final WorkspaceSyncBus? syncBus;

  StreamSubscription<WorkspaceSyncEvent>? _sub;
  final StreamController<String> _launchActionController =
      StreamController<String>.broadcast();
  bool _handlerBound = false;

  /// Emits warm-start widget / launcher shortcut / deep-link actions
  /// (`capture`, `money`, `planner`, `notes`, `vault`, `today`).
  Stream<String> get launchActions => _launchActionController.stream;

  HomeWidgetSyncService({
    this.getHabits,
    this.getTimeline,
    this.getSpend,
    this.syncBus,
  });

  void startListening() {
    if (!_handlerBound &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      _handlerBound = true;
      _channel.setMethodCallHandler((call) async {
        if (call.method == 'onLaunchAction') {
          final action = call.arguments as String?;
          if (action != null &&
              action.isNotEmpty &&
              !_launchActionController.isClosed) {
            _launchActionController.add(action);
          }
        }
      });
    }
    _sub?.cancel();
    _sub = syncBus?.stream.listen((event) {
      if (event.affectsAny(const {
        WorkspaceDomain.habits,
        WorkspaceDomain.timeline,
        WorkspaceDomain.money,
        WorkspaceDomain.planner,
      })) {
        unawaited(syncNow());
      }
    });
    unawaited(syncNow());
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
    if (_handlerBound) {
      _channel.setMethodCallHandler(null);
      _handlerBound = false;
    }
    if (!_launchActionController.isClosed) {
      await _launchActionController.close();
    }
  }

  Future<HomeWidgetSnapshot?> syncNow() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      final habits = getHabits != null ? await getHabits!() : const [];
      final timeline = getTimeline != null ? await getTimeline!() : const [];
      final spend = getSpend != null ? await getSpend!() : null;

      final habitsTotal = habits.length;
      final habitsDone = habits.where((h) => h.isDoneToday).length;
      final pendingTimeline = timeline.where((t) => !t.isDone).toList();
      final totalActions = habitsTotal + timeline.length;
      final doneActions = habitsDone + timeline.where((t) => t.isDone).length;
      final momentumPct = totalActions == 0
          ? 0
          : ((doneActions / totalActions) * 100).round().clamp(0, 100);

      final remainingSafe = spend != null && spend.dailySafeLimit > 0
          ? (spend.dailySafeLimit - spend.spentToday).clamp(
              0.0,
              spend.dailySafeLimit,
            )
          : 0.0;
      final next = pendingTimeline.isNotEmpty ? pendingTimeline.first : null;

      final snap = HomeWidgetSnapshot(
        momentumPct: momentumPct,
        habitsDone: habitsDone,
        habitsTotal: habitsTotal,
        safeSpendLabel: CurrencyUtils.format(remainingSafe, decimals: 0),
        nextTaskTitle: next?.title ?? 'Schedule clear for today',
        nextTaskTime: next?.time ?? 'All caught up',
      );

      await _channel.invokeMethod<void>(
        'updateWidgetData',
        snap.toChannelMap(),
      );
      return snap;
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Reads and clears any pending shortcut/widget launch action (`capture`,
  /// `money`, `planner`, `vault`, `today`).
  Future<String?> consumeLaunchAction() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return null;
    }
    try {
      return await _channel.invokeMethod<String>('consumeLaunchAction');
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
