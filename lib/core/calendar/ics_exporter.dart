import '../../features/planner/domain/entities/planner_item_entity.dart';

/// Pure-Dart RFC 5545 `.ics` calendar exporter for Planner tasks & reminders.
class IcsExporter {
  const IcsExporter();

  static String _escape(String raw) => raw
      .replaceAll(r'\', r'\\')
      .replaceAll(';', r'\;')
      .replaceAll(',', r'\,')
      .replaceAll('\n', r'\n');

  static String _formatStamp(DateTime dt) {
    final u = dt.toUtc();
    return '${u.year.toString().padLeft(4, '0')}'
        '${u.month.toString().padLeft(2, '0')}'
        '${u.day.toString().padLeft(2, '0')}T'
        '${u.hour.toString().padLeft(2, '0')}'
        '${u.minute.toString().padLeft(2, '0')}'
        '${u.second.toString().padLeft(2, '0')}Z';
  }

  static DateTime _parseItemStart(PlannerItemEntity item) {
    final datePart = DateTime.tryParse(item.date) ?? DateTime.now();
    final start = item.startTime?.trim();
    if (start == null || start.isEmpty) {
      return DateTime(datePart.year, datePart.month, datePart.day, 9, 0);
    }
    final hm = RegExp(
      r'^(\d{1,2}):(\d{2})(?:\s*([AaPp][Mm]))?$',
    ).firstMatch(start);
    if (hm == null) {
      return DateTime(datePart.year, datePart.month, datePart.day, 9, 0);
    }
    var hour = int.parse(hm.group(1)!);
    final minute = int.parse(hm.group(2)!);
    final meridiem = hm.group(3)?.toUpperCase();
    if (meridiem == 'PM' && hour < 12) hour += 12;
    if (meridiem == 'AM' && hour == 12) hour = 0;
    return DateTime(datePart.year, datePart.month, datePart.day, hour, minute);
  }

  static String export(List<PlannerItemEntity> items, {DateTime? now}) {
    final dtStamp = _formatStamp(now ?? DateTime.now());
    final buf = StringBuffer()
      ..writeln('BEGIN:VCALENDAR')
      ..writeln('VERSION:2.0')
      ..writeln('PRODID:-//Daily Life OS//Planner//EN')
      ..writeln('CALSCALE:GREGORIAN');

    for (final item in items) {
      final start = _parseItemStart(item);
      final end = start.add(const Duration(minutes: 30));
      buf
        ..writeln('BEGIN:VEVENT')
        ..writeln('UID:dailylifeos-planner-${item.id}@local')
        ..writeln('DTSTAMP:$dtStamp')
        ..writeln('DTSTART:${_formatStamp(start)}')
        ..writeln('DTEND:${_formatStamp(end)}')
        ..writeln('SUMMARY:${_escape(item.title)}')
        ..writeln('CATEGORIES:${_escape(item.category)}')
        ..writeln('STATUS:${item.isDone ? "COMPLETED" : "CONFIRMED"}');
      if (item.notes.trim().isNotEmpty) {
        buf.writeln('DESCRIPTION:${_escape(item.notes.trim())}');
      }
      if (item.repeatType == 'daily') {
        buf.writeln('RRULE:FREQ=DAILY');
      } else if (item.repeatType == 'weekly') {
        buf.writeln('RRULE:FREQ=WEEKLY');
      } else if (item.repeatType == 'monthly') {
        buf.writeln('RRULE:FREQ=MONTHLY');
      } else if (item.repeatType == 'weekdays') {
        buf.writeln('RRULE:FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR');
      }
      buf.writeln('END:VEVENT');
    }

    buf.writeln('END:VCALENDAR');
    return buf.toString();
  }
}
