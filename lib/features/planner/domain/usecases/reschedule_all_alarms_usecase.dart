import '../../../../core/notifications/notification_service.dart';
import '../repositories/planner_repository.dart';

/// Reschedules upcoming incomplete Planner reminders after app boot, restore,
/// or timezone changes so alarms never drift silently.
class RescheduleAllAlarmsUseCase {
  final PlannerRepository _plannerRepository;
  final NotificationService _notificationService;

  const RescheduleAllAlarmsUseCase({
    required this._plannerRepository,
    required this._notificationService,
  });

  Future<int> call({DateTime? now}) async {
    final ref = now ?? DateTime.now();
    final todayIso =
        '${ref.year.toString().padLeft(4, '0')}-'
        '${ref.month.toString().padLeft(2, '0')}-'
        '${ref.day.toString().padLeft(2, '0')}';

    final items = await _plannerRepository.getItemsForDate(todayIso);
    var scheduledCount = 0;

    for (final item in items) {
      if (item.isDone || item.startTime == null || item.startTime!.isEmpty) {
        continue;
      }
      final parsed = _parseScheduledTime(item.date, item.startTime!);
      if (parsed == null) continue;
      final fireAt = parsed.subtract(
        Duration(minutes: item.reminderOffsetMinutes),
      );
      if (fireAt.isBefore(ref)) continue;

      await _notificationService.scheduleNotification(
        id: 100000 + (item.id & 0xFFFF),
        title: item.title,
        body: item.notes.isNotEmpty
            ? item.notes
            : 'Scheduled in ${item.category}',
        scheduledDate: fireAt,
        payload: 'planner:${item.id}',
      );
      scheduledCount++;
    }
    return scheduledCount;
  }

  static DateTime? _parseScheduledTime(String dateIso, String timeRaw) {
    final date = DateTime.tryParse(dateIso);
    if (date == null) return null;
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?:\s*([AaPp][Mm]))?$',
    ).firstMatch(timeRaw.trim());
    if (match == null) return null;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final meridiem = match.group(3)?.toUpperCase();
    if (meridiem == 'PM' && hour < 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}
