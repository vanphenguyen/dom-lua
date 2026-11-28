import 'dart:math' as math;

import 'package:emberfield/game/board.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/game/round.dart';
import 'package:emberfield/game/solver.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every way to choose [k] of [n] cells.
Iterable<List<int>> combos(int n, int k) sync* {
  final c = List<int>.generate(k, (i) => i);
  while (true) {
    yield List.of(c);
    var i = k - 1;
    while (i >= 0 && c[i] == n - k + i) {
      i--;
    }
    if (i < 0) return;
    c[i]++;
    for (var j = i + 1; j < k; j++) {
      c[j] = c[j - 1] + 1;
    }
  }
}

void main() {
  group('1. no two placements share a number table', () {
    for (final (size, k) in [(5, 2), (5, 3), (6, 2), (6, 3)]) {
      test('${size}x$size, $k spots', () {
        final b = Board(size);
        final seen = <String>{};
        var total = 0;
        for (final spots in combos(b.cells, k)) {
          total++;
          seen.add([for (var c = 0; c < b.cells; c++) b.reading(c, spots)].join(','));
        }
        expect(seen.length, total);
      });
    }
  });

  group('2. daily puzzles are frozen', () {
    test('day numbers', () {
      expect(dailyNumber(2026, 1, 1), 1);
      expect(dailyNumber(2026, 4, 10), 100);
      expect(dailyNumber(2026, 12, 31), 365);
      expect(weekdayOf(1), DateTime.thursday);
      expect(weekdayOf(dailyNumber(2026, 11, 27)), DateTime.friday);
    });

    test('specs by weekday', () {
      expect(dailySpec(DateTime.monday).moves, 12);
      expect(dailySpec(DateTime.friday).spots, 4);
      expect(dailySpec(DateTime.sunday).moves, 16);
    });

    test('same date gives the same puzzle', () {
      final a = dailyPuzzle(2026, 11, 27);
      final b = dailyPuzzle(2026, 11, 27);
      expect(a.spots, b.spots);
    });

    // Written down once. If this fails, a change made every phone disagree
    // about today's puzzle: undo the change, do not edit the numbers.
    test('locked values', () {
      expect(_golden(), _expectedGolden);
    });
  });

  group('level table', () {
    test('matches docs/PUZZLE_MATH.md section 4', () {
      const moves = {
        1: 9, 2: 9, 3: 9, 4: 13, 5: 13, 6: 12, 7: 12, 8: 12, 9: 12,
        10: 15, 11: 15, 12: 14, 16: 14, 17: 13, 19: 13,
        20: 17, 21: 16, 25: 16, 26: 15, 40: 15,
      };
      moves.forEach((n, m) => expect(levelSpec(n).moves, m, reason: 'level $n'));
      expect(levelSpec(3).size, 5);
      expect(levelSpec(4).spots, 3);
      expect(levelSpec(10).spots, 4);
      expect(levelSpec(20).size, 7);
      expect(levelSpec(20).spots, 5);
    });
  });

  group('3. machine needs the measured number of touches', () {
    for (final (size, k, avg) in [
      // Measured with `dart run tool/measure.dart 300` against this solver.
      // The figures in docs/PUZZLE_MATH.md section 3 came from a rougher
      // Python model and read about one touch higher; this solver is stronger.
      (6, 3, 8.81),
      (6, 4, 11.30),
      (7, 3, 9.12),
    ]) {
      test('${size}x$size, $k spots, about $avg', () {
        final b = Board(size);
        final rng = _Rng(size * 100 + k);
        var sum = 0;
        const n = 60;
        for (var i = 0; i < n; i++) {
          final s = <int>{};
          while (s.length < k) {
            s.add(rng.next(b.cells));
          }
          sum += Solver.solve(b, s.toList()..sort());
        }
        final mean = sum / n;
        // ignore: avoid_print
        print('${size}x$size K=$k mean touches: $mean');
        expect(mean, closeTo(avg, avg * 0.10));
      });
    }
  });

  group('4. every generated puzzle can be solved in time', () {
    test('500 levels', () {
      for (var n = 1; n <= 500; n++) {
        final p = levelPuzzle(n % 40 + 1, run: n);
        expect(p.needed, lessThanOrEqualTo(p.spec.moves - 1), reason: '$n');
      }
    }, timeout: const Timeout(Duration(minutes: 10)));

    test('playing the machine route wins the round', () {
      final p = levelPuzzle(4);
      final round = Round(Board(p.spec.size), p.spots, p.spec.moves);
      expect(round.won, isFalse);
      for (final s in p.spots) {
        round.touch(s);
      }
      expect(round.won, isTrue);
    });
  });

  group('5. generation is quick', () {
    test('7x7, 5 spots', () {
      Board(7);
      levelPuzzle(20); // warm up caches
      final times = <int>[];
      for (var i = 0; i < 20; i++) {
        final sw = Stopwatch()..start();
        levelPuzzle(24 + i, run: 3);
        times.add(sw.elapsedMilliseconds);
      }
      times.sort();
      // ignore: avoid_print
      print('7x7 K=5 generation ms: $times');
      expect(times[times.length ~/ 2], lessThan(300));
    }, timeout: const Timeout(Duration(minutes: 5)));
  });

  group('deduction', () {
    test('one possibility is reported with its cell', () {
      final b = Board(5);
      final spots = [3, 17];
      final round = Round(b, spots, 99);
      for (final c in [0, 24, 12, 4, 20]) {
        round.touch(c);
      }
      final d = deduce(b, 2, round.touches);
      expect(d.possibilities, greaterThanOrEqualTo(1));
      if (d.solvable) expect(d.spots, spots);
    });

    test('truth is always among the candidates', () {
      final b = Board(6);
      final rng = _Rng(5);
      for (var i = 0; i < 30; i++) {
        final s = <int>{};
        while (s.length < 3) {
          s.add(rng.next(b.cells));
        }
        final spots = s.toList()..sort();
        final round = Round(b, spots, 99);
        for (var t = 0; t < 4; t++) {
          round.touch(rng.next(b.cells));
        }
        final c = consistent(b, 3, round.touches);
        final all = [for (var j = 0; j < c.count; j++) (c.at(j)..sort()).join(',')];
        expect(all, contains(spots.join(',')));
      }
    });
  });
}

/// A tiny generator for the tests, so they do not depend on `Prng` itself.
class _Rng {
  _Rng(int seed) : _r = math.Random(seed);
  final math.Random _r;
  int next(int max) => _r.nextInt(max);
}

String _golden() {
  final out = <String>[];
  for (final n in [1, 100, 365]) {
    // Day n of 2026.
    final date = DateTime.utc(2026, 1, 1).add(Duration(days: n - 1));
    final p = dailyPuzzle(date.year, date.month, date.day);
    out.add('$n:${p.spec.size}/${p.spec.spots}/${p.spec.moves}:${p.spots.join(",")}');
  }
  return out.join('|');
}

const _expectedGolden =
    '1:6/3/12:0,6,19|100:6/4/15:0,11,13,25|365:6/3/12:18,24,27';
