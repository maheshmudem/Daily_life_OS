import 'dart:async';

import 'package:flutter/foundation.dart';

/// Domains across Daily Life OS that participate in real-time cross-tab sync.
enum WorkspaceDomain { habits, timeline, planner, money, notes, vault, profile }

/// Broadcast notification emitted whenever any module mutates local workspace
/// state so other mounted tabs and views refresh automatically.
@immutable
class WorkspaceSyncEvent {
  final Set<WorkspaceDomain> domains;
  final String origin;
  final DateTime timestamp;

  const WorkspaceSyncEvent({
    required this.domains,
    required this.origin,
    required this.timestamp,
  });

  bool affectsAny(Set<WorkspaceDomain> targets) =>
      domains.any(targets.contains);
}

/// Lightweight, zero-overhead cross-module event bus.
///
/// Each active BLoC or dashboard view subscribes to domains it renders and
/// ignores events whose [WorkspaceSyncEvent.origin] matches its own instance ID,
/// preventing redundant self-reloads while keeping every open tab in sync.
class WorkspaceSyncBus {
  static final WorkspaceSyncBus instance = WorkspaceSyncBus();

  final StreamController<WorkspaceSyncEvent> _controller =
      StreamController<WorkspaceSyncEvent>.broadcast();

  Stream<WorkspaceSyncEvent> get stream => _controller.stream;

  void notify(Set<WorkspaceDomain> domains, {String origin = 'workspace'}) {
    if (domains.isEmpty || _controller.isClosed) return;
    _controller.add(
      WorkspaceSyncEvent(
        domains: Set<WorkspaceDomain>.unmodifiable(domains),
        origin: origin,
        timestamp: DateTime.now(),
      ),
    );
  }

  void notifyAll({String origin = 'workspace'}) {
    notify(WorkspaceDomain.values.toSet(), origin: origin);
  }

  void dispose() {
    if (!_controller.isClosed) {
      _controller.close();
    }
  }
}
