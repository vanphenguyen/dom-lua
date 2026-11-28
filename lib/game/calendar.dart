import 'puzzle_gen.dart';

/// Dates and day numbers, for the map of the field.
///
/// [dailyNumber] in puzzle_gen.dart turns a date into a day number; these
/// helpers go the other way and walk whole months. Plain integer arithmetic
/// throughout, so nothing depends on the time zone.
///
/// Day 1 is 2026-01-01. Day numbers below 1 are before the game existed and
/// are never shown.
class Day {
  const Day(this.year, this.month, this.day);

  /// The date of a day number.
  factory Day.of(int number) {
    // Inverse of daysFromCivil, from Howard Hinnant's civil-date algorithms.
    final z = number - 1 + 719468 + _epochShift;
    final era = (z >= 0 ? z : z - 146096) ~/ 146097;
    final doe = z - era * 146097;
    final yoe =
        (doe - doe ~/ 1460 + doe ~/ 36524 - doe ~/ 146096) ~/ 365;
    final y = yoe + era * 400;
    final doy = doe - (365 * yoe + yoe ~/ 4 - yoe ~/ 100);
    final mp = (5 * doy + 2) ~/ 153;
    final d = doy - (153 * mp + 2) ~/ 5 + 1;
    final m = mp + (mp < 10 ? 3 : -9);
    return Day(m <= 2 ? y + 1 : y, m, d);
  }

  /// Today, by the phone's own clock.
  factory Day.today() {
    final now = (clock ?? DateTime.now)();
    return Day(now.year, now.month, now.day);
  }

  /// Fixes what "today" means. Null in the real app, which reads the clock.
  ///
  /// Only the screenshot tool and tests set this, so a picture of the map
  /// shows the same month every time it is drawn. Always put it back to null
  /// afterwards.
  static DateTime Function()? clock;

  /// Days from 1970-01-01 to 2026-01-01, so [Day.of] inverts [dailyNumber].
  static const _epochShift = 20454;

  final int year;
  final int month;
  final int day;

  int get number => dailyNumber(year, month, day);

  /// 1 = Monday ... 7 = Sunday.
  int get weekday => weekdayOf(number);

  Day get firstOfMonth => Day(year, month, 1);

  Day addMonths(int delta) {
    final total = year * 12 + (month - 1) + delta;
    return Day(total ~/ 12, total % 12 + 1, 1);
  }

  /// Every day of this month, in order.
  List<Day> monthDays() {
    final next = addMonths(1);
    final length = next.firstOfMonth.number - firstOfMonth.number;
    return [for (var i = 0; i < length; i++) Day(year, month, 1 + i)];
  }

  /// Blank cells to put before day 1 so the month lines up under Mon..Sun.
  int get leadingBlanks => firstOfMonth.weekday - 1;

  bool get isSameMonthAsToday {
    final t = Day.today();
    return t.year == year && t.month == month;
  }

  bool operator <(Day other) => number < other.number;

  @override
  bool operator ==(Object other) =>
      other is Day &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';
}
