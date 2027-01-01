// lib/core/nlp/nlp_parser.dart
// Offline NLP Quick-Add parser — zero network, zero ML runtime.
// RAM: ~0.1 MB (pure Dart regex + lookup tables).
//
// Parses: "Check trade tomorrow 12 pm !high #trading"
// Output: NlpResult(title, dueDate, rrule, priority, tags)
//
// Supported patterns:
//   Date: today, tomorrow, next Mon-Sun, in X days/hours, on 5th, Jan 15
//   Time: 9am, 12:30pm, 2:00 PM, noon, midnight
//   Recurrence: every day, every week, every Monday, every month on 5th
//   Priority: !low !medium !high !critical (or !! = critical)
//   Tags: #word

class NlpResult {
  const NlpResult({
    required this.title,
    this.dueDate,
    this.rrule,
    this.priority = 0,
    this.tags = const [],
  });

  final String title;
  final DateTime? dueDate;
  final String? rrule; // RFC 5545 RRULE string
  final int priority; // 0=none 1=low 2=medium 3=high 4=critical
  final List<String> tags;

  @override
  String toString() =>
      'NlpResult(title=$title, due=$dueDate, rrule=$rrule, priority=$priority, tags=$tags)';
}

class MxcroNlpParser {
  // ─── Priority ──────────────────────────────────────────────────────────────

  static const _priorityMap = {
    '!critical': 4,
    '!!': 4,
    '!high': 3,
    '!h': 3,
    '!medium': 2,
    '!med': 2,
    '!m': 2,
    '!low': 1,
    '!l': 1,
  };

  // ─── Days of week ──────────────────────────────────────────────────────────

  static const _dayNames = {
    'monday': 1, 'mon': 1,
    'tuesday': 2, 'tue': 2, 'tues': 2,
    'wednesday': 3, 'wed': 3,
    'thursday': 4, 'thu': 4, 'thur': 4, 'thurs': 4,
    'friday': 5, 'fri': 5,
    'saturday': 6, 'sat': 6,
    'sunday': 7, 'sun': 7,
  };

  static const _monthNames = {
    'jan': 1, 'january': 1,
    'feb': 2, 'february': 2,
    'mar': 3, 'march': 3,
    'apr': 4, 'april': 4,
    'may': 5,
    'jun': 6, 'june': 6,
    'jul': 7, 'july': 7,
    'aug': 8, 'august': 8,
    'sep': 9, 'sept': 9, 'september': 9,
    'oct': 10, 'october': 10,
    'nov': 11, 'november': 11,
    'dec': 12, 'december': 12,
  };

  // ─── Entry point ───────────────────────────────────────────────────────────

  static NlpResult parse(String input) {
    String text = input.trim();

    // 1. Extract tags (#word)
    final tags = <String>[];
    text = text.replaceAllMapped(RegExp(r'#(\w+)'), (m) {
      tags.add(m.group(1)!.toLowerCase());
      return '';
    }).trim();

    // 2. Extract priority (!high etc.)
    int priority = 0;
    for (final entry in _priorityMap.entries) {
      if (text.toLowerCase().contains(entry.key)) {
        priority = entry.value;
        text = text.replaceAll(
            RegExp(RegExp.escape(entry.key), caseSensitive: false), '').trim();
        break;
      }
    }

    // 3. Extract recurrence
    String? rrule;
    (text, rrule) = _extractRrule(text);

    // 4. Extract date + time
    DateTime? dueDate;
    (text, dueDate) = _extractDateTime(text);

    // 5. Clean up title
    final title = text.replaceAll(RegExp(r'\s{2,}'), ' ').trim();

    return NlpResult(
      title: title.isEmpty ? 'Untitled' : title,
      dueDate: dueDate,
      rrule: rrule,
      priority: priority,
      tags: tags,
    );
  }

  // ─── Recurrence ────────────────────────────────────────────────────────────

  static (String, String?) _extractRrule(String text) {
    final lower = text.toLowerCase();

    // "every day" / "daily"
    if (lower.contains('every day') || lower.contains('daily')) {
      return (
        text.replaceAll(RegExp(r'every day|daily', caseSensitive: false), '').trim(),
        'FREQ=DAILY'
      );
    }

    // "every week" / "weekly"
    if (lower.contains('every week') || lower.contains('weekly')) {
      return (
        text.replaceAll(RegExp(r'every week|weekly', caseSensitive: false), '').trim(),
        'FREQ=WEEKLY'
      );
    }

    // "every month" / "monthly"
    if (lower.contains('every month') || lower.contains('monthly')) {
      // Check for "every month on Xth"
      final dayMatch =
          RegExp(r'on the (\d+)(?:st|nd|rd|th)', caseSensitive: false)
              .firstMatch(text);
      if (dayMatch != null) {
        final day = dayMatch.group(1);
        final cleaned = text
            .replaceAll(RegExp(r'every month|monthly', caseSensitive: false), '')
            .replaceAll(dayMatch.group(0)!, '')
            .trim();
        return (cleaned, 'FREQ=MONTHLY;BYMONTHDAY=$day');
      }
      return (
        text.replaceAll(RegExp(r'every month|monthly', caseSensitive: false), '').trim(),
        'FREQ=MONTHLY'
      );
    }

    // "every year" / "yearly" / "annually"
    if (lower.contains('every year') ||
        lower.contains('yearly') ||
        lower.contains('annually')) {
      return (
        text.replaceAll(
            RegExp(r'every year|yearly|annually', caseSensitive: false), '').trim(),
        'FREQ=YEARLY'
      );
    }

    // "every Monday/Tuesday/..."
    for (final entry in _dayNames.entries) {
      final pattern = RegExp('every ${entry.key}', caseSensitive: false);
      if (lower.contains(pattern.pattern)) {
        return (
          text.replaceAll(pattern, '').trim(),
          'FREQ=WEEKLY;BYDAY=${_byday(entry.value)}'
        );
      }
    }

    return (text, null);
  }

  static String _byday(int iso) {
    const map = {1: 'MO', 2: 'TU', 3: 'WE', 4: 'TH', 5: 'FR', 6: 'SA', 7: 'SU'};
    return map[iso]!;
  }

  // ─── DateTime ──────────────────────────────────────────────────────────────

  static (String, DateTime?) _extractDateTime(String text) {
    final now = DateTime.now();
    int? hour, minute;
    DateTime? date;

    // Extract time first
    final timeMatch = RegExp(
      r'\b(\d{1,2})(?::(\d{2}))?\s*(am|pm|AM|PM)\b'
      r'|\b(noon|midnight)\b',
      caseSensitive: false,
    ).firstMatch(text);

    if (timeMatch != null) {
      final raw = timeMatch.group(0)!.toLowerCase();
      if (raw == 'noon') {
        hour = 12;
        minute = 0;
      } else if (raw == 'midnight') {
        hour = 0;
        minute = 0;
      } else {
        hour = int.parse(timeMatch.group(1)!);
        minute = timeMatch.group(2) != null ? int.parse(timeMatch.group(2)!) : 0;
        final period = timeMatch.group(3)?.toLowerCase() ?? '';
        if (period == 'pm' && hour != 12) hour += 12;
        if (period == 'am' && hour == 12) hour = 0;
      }
      text = text.replaceFirst(timeMatch.group(0)!, '').trim();
    }

    final lower = text.toLowerCase();

    // today / tomorrow
    if (lower.contains('today')) {
      date = DateTime(now.year, now.month, now.day);
      text = text.replaceAll(RegExp(r'\btoday\b', caseSensitive: false), '').trim();
    } else if (lower.contains('tomorrow')) {
      date = DateTime(now.year, now.month, now.day + 1);
      text =
          text.replaceAll(RegExp(r'\btomorrow\b', caseSensitive: false), '').trim();
    } else {
      // next Monday/Tuesday/...
      for (final entry in _dayNames.entries) {
        final p = RegExp('next ${entry.key}', caseSensitive: false);
        if (lower.contains(p.pattern)) {
          date = _nextWeekday(now, entry.value);
          text = text.replaceAll(p, '').trim();
          break;
        }
      }

      if (date == null) {
        // "in X days" / "in X hours"
        final inMatch =
            RegExp(r'\bin (\d+) (day|days|hour|hours)\b', caseSensitive: false)
                .firstMatch(text);
        if (inMatch != null) {
          final n = int.parse(inMatch.group(1)!);
          final unit = inMatch.group(2)!.toLowerCase();
          final delta = unit.startsWith('hour')
              ? Duration(hours: n)
              : Duration(days: n);
          date = now.add(delta);
          if (hour == null) {
            hour = date.hour;
            minute = date.minute;
          }
          text = text.replaceFirst(inMatch.group(0)!, '').trim();
        }
      }

      if (date == null) {
        // "on 5th" / "on the 5th"
        final ordMatch =
            RegExp(r'\bon (?:the )?(\d{1,2})(?:st|nd|rd|th)\b', caseSensitive: false)
                .firstMatch(text);
        if (ordMatch != null) {
          final day = int.parse(ordMatch.group(1)!);
          date = DateTime(now.year, now.month, day);
          if (date.isBefore(now)) {
            date = DateTime(now.year, now.month + 1, day);
          }
          text = text.replaceFirst(ordMatch.group(0)!, '').trim();
        }
      }

      if (date == null) {
        // "Jan 15" / "January 15"
        final monthPattern = _monthNames.keys.join('|');
        final monthDayMatch =
            RegExp('\\b($monthPattern)\\.?\\s+(\\d{1,2})\\b',
                    caseSensitive: false)
                .firstMatch(text);
        if (monthDayMatch != null) {
          final month = _monthNames[monthDayMatch.group(1)!.toLowerCase()]!;
          final day = int.parse(monthDayMatch.group(2)!);
          date = DateTime(now.year, month, day);
          if (date.isBefore(now)) date = DateTime(now.year + 1, month, day);
          text = text.replaceFirst(monthDayMatch.group(0)!, '').trim();
        }
      }
    }

    if (date == null && (hour != null)) {
      // Time given but no date → assume today; if past, assume tomorrow
      date = DateTime(now.year, now.month, now.day);
    }

    if (date != null && hour != null) {
      date = DateTime(date.year, date.month, date.day, hour, minute ?? 0);
    } else if (date != null) {
      date = DateTime(date.year, date.month, date.day, 9, 0); // default 9 AM
    }

    // If the resulting datetime is in the past (by > 1 min), push to tomorrow
    if (date != null && date.isBefore(now.subtract(const Duration(minutes: 1)))) {
      date = date.add(const Duration(days: 1));
    }

    return (text, date);
  }

  static DateTime _nextWeekday(DateTime from, int targetIso) {
    int diff = targetIso - from.weekday;
    if (diff <= 0) diff += 7;
    return DateTime(from.year, from.month, from.day + diff);
  }
}
