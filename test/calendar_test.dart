import 'package:emberfield/game/calendar.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Day.of inverts dailyNumber', () {
    test('known dates', () {
      expect(Day.of(1), const Day(2026, 1, 1));
      expect(Day.of(100), const Day(2026, 4, 10));
      expect(Day.of(365), const Day(2026, 12, 31));
      expect(Day.of(366), const Day(2027, 1, 1));
    });

    test('round trip over twelve years, every day', () {
      // 2026-01-01 .. 2037-12-31, which covers three leap years and the
      // century rule is not in range but the 4-year rule is.
      for (var n = 1; n <= 4383; n++) {
        final d = Day.of(n);
        expect(d.number, n, reason: 'day $n came back as $d');
      }
    });

    test('day numbers before the game are still consistent', () {
      expect(Day.of(0), const Day(2025, 12, 31));
      expect(Day.of(0).number, 0);
      expect(Day.of(-30).number, -30);
    });
  });

  group('weekdays', () {
    test('2026-01-01 is a Thursday', () {
      expect(const Day(2026, 1, 1).weekday, DateTime.thursday);
    });

    test('matches DateTime for a long stretch', () {
      for (var n = 1; n <= 1200; n++) {
        final d = Day.of(n);
        final dt = DateTime.utc(d.year, d.month, d.day);
        expect(d.weekday, dt.weekday, reason: '$d');
      }
    });
  });

  group('months', () {
    test('lengths, including February', () {
      expect(const Day(2026, 1, 1).monthDays().length, 31);
      expect(const Day(2026, 2, 1).monthDays().length, 28);
      expect(const Day(2028, 2, 1).monthDays().length, 29); // leap year
      expect(const Day(2026, 4, 1).monthDays().length, 30);
      expect(const Day(2026, 12, 1).monthDays().length, 31);
    });

    test('addMonths crosses the year end', () {
      expect(const Day(2026, 12, 9).addMonths(1), const Day(2027, 1, 1));
      expect(const Day(2026, 1, 9).addMonths(-1), const Day(2025, 12, 1));
      expect(const Day(2026, 5, 9).addMonths(12), const Day(2027, 5, 1));
    });

    test('leading blanks line the month up under Mon..Sun', () {
      // 2026-01-01 is a Thursday, so three blanks before it.
      expect(const Day(2026, 1, 1).leadingBlanks, 3);
      // 2026-02-01 is a Sunday: six blanks.
      expect(const Day(2026, 2, 1).leadingBlanks, 6);
    });

    test('every month of twelve years starts where its weekday says', () {
      for (var m = 0; m < 144; m++) {
        final month = const Day(2026, 1, 1).addMonths(m);
        expect(month.leadingBlanks, month.weekday - 1, reason: '$month');
        expect(month.monthDays().first, month, reason: '$month');
        expect(month.monthDays().last.month, month.month, reason: '$month');
      }
    });
  });
}
