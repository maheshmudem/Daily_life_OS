import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/monitoring/app_monitor.dart';
import '../../../../core/notifications/notification_service.dart';
import '../../../../core/sync/workspace_sync_bus.dart';
import '../../domain/entities/planner_item_entity.dart';
import '../../domain/usecases/get_planner_items_usecase.dart';
import '../../domain/usecases/manage_planner_items_usecase.dart';
import 'planner_event.dart';
import 'planner_state.dart';

export 'planner_event.dart';
export 'planner_state.dart';

class PlannerBloc extends Bloc<PlannerEvent, PlannerState> {
  final GetPlannerItemsUseCase getPlannerItemsUseCase;
  final TogglePlannerItemUseCase togglePlannerItemUseCase;
  final DeletePlannerItemUseCase deletePlannerItemUseCase;
  final AddPlannerItemUseCase addPlannerItemUseCase;
  final UpdatePlannerItemUseCase updatePlannerItemUseCase;
  final ClearCompletedPlannerItemsUseCase? clearCompletedPlannerItemsUseCase;
  final NotificationService? notificationService;
  final WorkspaceSyncBus? syncBus;

  late final String _instanceOrigin = 'planner_bloc_${identityHashCode(this)}';
  StreamSubscription<WorkspaceSyncEvent>? _syncSub;
  String _currentDate = 'all';

  /// Deterministic notification ID shared across create, update, and delete
  /// flows so updating or deleting any reminder always targets the exact alarm.
  static int reminderNotificationId({
    required String title,
    required String isoDate,
    String? startTime,
  }) {
    final normalizedDate = isoDate.length >= 10
        ? isoDate.substring(0, 10)
        : isoDate.trim();
    final normalizedTime = (startTime ?? '').trim();
    return ('${title.trim()}$normalizedDate$normalizedTime').hashCode &
        0x7FFFFFFF;
  }

  PlannerBloc({
    required this.getPlannerItemsUseCase,
    required this.togglePlannerItemUseCase,
    required this.deletePlannerItemUseCase,
    required this.addPlannerItemUseCase,
    required this.updatePlannerItemUseCase,
    this.clearCompletedPlannerItemsUseCase,
    this.notificationService,
    this.syncBus,
  }) : super(PlannerInitial()) {
    on<LoadPlanner>(_onLoad);
    on<TogglePlannerItem>(_onToggle);
    on<DeletePlannerItem>(_onDelete);
    on<ClearCompletedPlannerItems>(_onClearCompleted);
    on<AddPlannerItem>(_onAdd);
    on<UpdatePlannerItem>(_onUpdate);

    _syncSub = syncBus?.stream.listen((event) {
      if (event.origin != _instanceOrigin &&
          event.affectsAny(const {WorkspaceDomain.planner}) &&
          !isClosed) {
        add(LoadPlanner(_currentDate));
      }
    });
  }

  @override
  Future<void> close() async {
    await _syncSub?.cancel();
    return super.close();
  }

  void _broadcastMutation() {
    syncBus?.notify(const {WorkspaceDomain.planner}, origin: _instanceOrigin);
  }

  Future<void> _onLoad(LoadPlanner event, Emitter<PlannerState> emit) async {
    _currentDate = event.date;
    if (state is! PlannerLoaded) {
      emit(PlannerLoading());
    }
    try {
      final items = await getPlannerItemsUseCase(event.date);
      emit(PlannerLoaded(items: items, date: event.date));
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'planner.load');
      emit(PlannerError(e.toString()));
    }
  }

  Future<void> _reload(Emitter<PlannerState> emit) async {
    final items = await getPlannerItemsUseCase(_currentDate);
    emit(PlannerLoaded(items: items, date: _currentDate));
  }

  Future<void> _onToggle(
    TogglePlannerItem event,
    Emitter<PlannerState> emit,
  ) async {
    final previous = state;
    if (previous is PlannerLoaded) {
      final optimisticItems = previous.items.map((item) {
        if (item.id != event.id) return item;
        return PlannerItemEntity(
          id: item.id,
          title: item.title,
          date: item.date,
          startTime: item.startTime,
          endTime: item.endTime,
          category: item.category,
          colorValue: item.colorValue,
          iconCodePoint: item.iconCodePoint,
          isDone: !item.isDone,
          notes: item.notes,
          repeatType: item.repeatType,
          repeatDays: item.repeatDays,
          endDate: item.endDate,
          priority: item.priority,
          reminderOffsetMinutes: item.reminderOffsetMinutes,
          checklist: item.checklist,
          completedDates: item.completedDates,
        );
      }).toList();
      emit(PlannerLoaded(items: optimisticItems, date: previous.date));
    }
    try {
      await togglePlannerItemUseCase(
        event.id,
        targetDate: event.targetDate ?? _currentDate,
      );
      await _reload(emit);
      _broadcastMutation();
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'planner.toggle');
      if (previous is PlannerLoaded) {
        emit(previous);
      } else {
        emit(PlannerError(e.toString()));
      }
    }
  }

  Future<void> _onDelete(
    DeletePlannerItem event,
    Emitter<PlannerState> emit,
  ) async {
    final current = state;
    PlannerItemEntity? target;
    if (current is PlannerLoaded) {
      for (final item in current.items) {
        if (item.id == event.id) {
          target = item;
          break;
        }
      }
    }
    try {
      await deletePlannerItemUseCase(event.id);
      if (target != null && notificationService != null) {
        final notifId = reminderNotificationId(
          title: target.title,
          isoDate: target.date,
          startTime: target.startTime,
        );
        try {
          await notificationService!.cancelNotification(notifId);
        } catch (_) {}
      }
      await _reload(emit);
      _broadcastMutation();
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'planner.delete');
      if (state is! PlannerLoaded) {
        emit(PlannerError(e.toString()));
      }
    }
  }

  Future<void> _onClearCompleted(
    ClearCompletedPlannerItems event,
    Emitter<PlannerState> emit,
  ) async {
    try {
      if (clearCompletedPlannerItemsUseCase != null) {
        await clearCompletedPlannerItemsUseCase!();
      }
      await _reload(emit);
      _broadcastMutation();
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'planner.clearCompleted');
      if (state is! PlannerLoaded) {
        emit(PlannerError(e.toString()));
      }
    }
  }

  Future<void> _onAdd(AddPlannerItem event, Emitter<PlannerState> emit) async {
    try {
      await addPlannerItemUseCase(
        title: event.title,
        date: event.date,
        startTime: event.startTime,
        endTime: event.endTime,
        category: event.category,
        colorValue: event.colorValue,
        iconCodePoint: event.iconCodePoint,
        repeatType: event.repeatType,
        repeatDays: event.repeatDays,
        endDate: event.endDate,
        priority: event.priority,
        reminderOffsetMinutes: event.reminderOffsetMinutes,
        checklist: event.checklist,
        notes: event.notes,
      );
      await _reload(emit);
      _broadcastMutation();
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'planner.add');
      if (state is! PlannerLoaded) {
        emit(PlannerError(e.toString()));
      }
    }
  }

  Future<void> _onUpdate(
    UpdatePlannerItem event,
    Emitter<PlannerState> emit,
  ) async {
    try {
      await updatePlannerItemUseCase(
        id: event.id,
        title: event.title,
        date: event.date,
        startTime: event.startTime,
        endTime: event.endTime,
        category: event.category,
        colorValue: event.colorValue,
        iconCodePoint: event.iconCodePoint,
        repeatType: event.repeatType,
        repeatDays: event.repeatDays,
        endDate: event.endDate,
        priority: event.priority,
        reminderOffsetMinutes: event.reminderOffsetMinutes,
        checklist: event.checklist,
        notes: event.notes,
      );
      await _reload(emit);
      _broadcastMutation();
    } catch (e, st) {
      AppMonitor.instance.recordError(e, st, source: 'planner.update');
      if (state is! PlannerLoaded) {
        emit(PlannerError(e.toString()));
      }
    }
  }
}
