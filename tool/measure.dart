// Measures how many touches the machine needs, for docs/PUZZLE_MATH.md
// section 3. Run: dart run tool/measure.dart [puzzles per size]
// ignore_for_file: avoid_print
import 'dart:math' as math;

import 'package:emberfield/game/board.dart';
import 'package:emberfield/game/solver.dart';

void main(List<String> args) {
  final n = args.isEmpty ? 300 : int.parse(args.first);
  for (final (size, k) in [(5, 2), (6, 2), (6, 3), (7, 3), (6, 4), (7, 4), (6, 5), (7, 5)]) {
    final b = Board(size);
    final rng = math.Random(size * 100 + k + 7);
    final counts = <int>[];
    final sw = Stopwatch()..start();
    for (var i = 0; i < n; i++) {
      final s = <int>{};
      while (s.length < k) {
        s.add(rng.nextInt(b.cells));
      }
      counts.add(Solver.solve(b, s.toList()..sort()));
    }
    counts.sort();
    final mean = counts.reduce((a, b) => a + b) / n;
    final p95 = counts[(n * 0.95).ceil() - 1];
    print('${size}x$size K=$k  mean ${mean.toStringAsFixed(2)}  p95 $p95  '
        'max ${counts.last}  (${sw.elapsedMilliseconds} ms)');
  }
}
