import 'board.dart';
import 'prng.dart';
import 'solver.dart';

/// Size, spot count and touches allowed for one puzzle.
class Spec {
  const Spec(this.size, this.spots, this.moves);

  final int size;
  final int spots;
  final int moves;

  @override
  String toString() => 'Spec(${size}x$size, $spots spots, $moves moves)';
}

class Puzzle {
  const Puzzle(this.spec, this.spots, this.needed);

  /// The spec actually used. Its spot count can be lower than asked for when
  /// the generator had to step down (docs/PUZZLE_MATH.md section 5).
  final Spec spec;

  /// Sorted cell numbers.
  final List<int> spots;

  /// Touches the machine needs.
  final int needed;
}

/// Touches the machine needs on average, by number of spots
/// (docs/PUZZLE_MATH.md section 3).
///
/// Measured with `dart run tool/measure.dart 300` against this solver, not
/// with the rougher Python model used while designing. Each spot count is
/// paired with the one board size [levelSpec] uses for it, so the value is
/// that pairing's own figure: 2 spots on 5×5, 3 and 4 on 6×6, 5 on 7×7.
///
/// Replacing a value here changes every move budget and every puzzle:
/// see CLAUDE.md rule 1.
const machineAverage = {2: 5.84, 3: 8.81, 4: 11.30, 5: 14.87};

/// Frozen after release. See CLAUDE.md rule 1.
const tries = 200;

/// Spec of level [n] (1-based) of "Đốm nối đốm".
Spec levelSpec(int n) {
  final k = n < 4 ? 2 : n < 10 ? 3 : n < 20 ? 4 : 5;
  final size = n < 4 ? 5 : n < 20 ? 6 : 7;
  // 1.45 × 0.985^(n-1), never below 1. Repeated multiplication, not pow(),
  // so every platform rounds the same way.
  var slack = 1.45;
  for (var i = 1; i < n && slack > 1.0; i++) {
    slack *= 0.985;
  }
  if (slack < 1.0) slack = 1.0;
  final moves = (machineAverage[k]! * slack - 1e-9).ceil();
  return Spec(size, k, moves);
}

/// Spec of the daily puzzle for [weekday] (1 = Monday ... 7 = Sunday).
Spec dailySpec(int weekday) {
  if (weekday == DateTime.friday || weekday == DateTime.saturday) {
    return const Spec(6, 4, 15);
  }
  if (weekday == DateTime.sunday) return const Spec(6, 3, 16);
  return const Spec(6, 3, 12);
}

/// Day count since 2026-01-01 for a calendar date, using plain integer
/// arithmetic so it never depends on time zones or the platform.
int dailyNumber(int year, int month, int day) {
  int daysFromCivil(int y, int m, int d) {
    final yy = m <= 2 ? y - 1 : y;
    final era = (yy >= 0 ? yy : yy - 399) ~/ 400;
    final yoe = yy - era * 400;
    final doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) ~/ 5 + d - 1;
    final doe = yoe * 365 + yoe ~/ 4 - yoe ~/ 100 + doy;
    return era * 146097 + doe - 719468;
  }

  return daysFromCivil(year, month, day) - daysFromCivil(2026, 1, 1) + 1;
}

/// Weekday (1 = Monday ... 7 = Sunday) of a day number.
int weekdayOf(int dayNumber) {
  // 2026-01-01 is a Thursday.
  return (dayNumber - 1 + 3) % 7 + 1;
}

/// Makes a puzzle for [spec] from [seed]. The same seed and spec give the
/// same puzzle on every device.
Puzzle generate(Spec spec, int seed) {
  final rng = Prng(seed);
  var k = spec.spots;
  while (true) {
    final board = Board(spec.size);
    for (var attempt = 0; attempt < tries; attempt++) {
      final spots = <int>{};
      while (spots.length < k) {
        spots.add(rng.nextInt(board.cells));
      }
      final list = spots.toList()..sort();
      final needed = Solver.solve(board, list);
      if (needed <= spec.moves - 1) {
        return Puzzle(Spec(spec.size, k, spec.moves), list, needed);
      }
    }
    if (k == 1) {
      // Cannot happen for the specs the game uses; stop rather than loop.
      throw StateError('No puzzle found for $spec');
    }
    k--;
  }
}

/// Daily puzzles already worked out, keyed by day number.
///
/// [generate] searches: it invents a layout, solves it, and tries again until
/// one needs few enough touches. That costs about 6 ms for a three-ember day
/// and up to 21 ms for a four-ember one, measured with `dart run`.
///
/// The map draws a whole month of tiles and each tile needs its day's embers,
/// so without this a month cost 169 ms to draw, and a month of Fridays 636 ms
/// — a visible stall every time the map is opened or the month is changed.
/// The answer for a given day never changes, so it is worth keeping.
final _dailyCache = <int, Puzzle>{};

/// Roughly four months of days. Plenty for the map, and small enough that the
/// memory never matters.
const _dailyCacheLimit = 128;

/// The daily puzzle for a calendar date.
Puzzle dailyPuzzle(int year, int month, int day) =>
    dailyPuzzleOf(dailyNumber(year, month, day));

/// The daily puzzle for a day number, but only if it is already worked out.
///
/// For drawing: a map tile that called [dailyPuzzleOf] would generate during
/// layout and stall the frame. This lets the tile draw what it has and fill in
/// the embers once [warmDailyCache] reaches that day.
Puzzle? cachedDailyPuzzle(int dayNumber) => _dailyCache[dayNumber];

/// The daily puzzle for a day number.
Puzzle dailyPuzzleOf(int dayNumber) {
  final hit = _dailyCache[dayNumber];
  if (hit != null) return hit;

  final made = generate(
    dailySpec(weekdayOf(dayNumber)),
    dayNumber * 7919 + 20260101,
  );
  if (_dailyCache.length >= _dailyCacheLimit) {
    // Oldest first: Map keeps insertion order, so this drops the day least
    // recently worked out.
    _dailyCache.remove(_dailyCache.keys.first);
  }
  _dailyCache[dayNumber] = made;
  return made;
}

/// Works out a stretch of days ahead of time, so the map opens without a
/// stall. Safe to call more than once; days already known cost nothing.
///
/// Two days at a time, yielding in between, so the work never holds a frame
/// for long. Doing the whole stretch in one go would stall for a fifth of a
/// second, which is exactly the stutter this is meant to avoid.
Future<void> warmDailyCache(int fromDayNumber, int toDayNumber) async {
  for (var n = fromDayNumber; n <= toDayNumber; n++) {
    if (n < 1) continue;
    dailyPuzzleOf(n);
    if (n.isEven) await Future<void>.delayed(Duration.zero);
  }
}

/// Level [n] of "Đốm nối đốm". [run] separates one run from the next.
Puzzle levelPuzzle(int n, {int run = 0}) {
  return generate(levelSpec(n), (run * 1009 + n) * 104729 + 11);
}
