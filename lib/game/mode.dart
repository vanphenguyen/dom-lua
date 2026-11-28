import 'calendar.dart';
import 'puzzle_gen.dart';

/// The three ways to play (docs/GAME_DESIGN.md).
enum GameMode {
  /// One field a day, the same on every device.
  daily,

  /// Level after level until the touches run out. The record mode.
  endless,

  /// Pick a size, no limit on touches, nothing recorded.
  practice,
}

/// The four practice levels.
enum PracticeLevel {
  easy(5, 2),
  normal(6, 3),
  hard(6, 4),
  veryHard(7, 5);

  const PracticeLevel(this.size, this.spots);

  final int size;
  final int spots;

  /// No limit: the whole board is always enough.
  Spec get spec => Spec(size, spots, size * size);
}

/// What to play next, worked out from the mode.
class Deal {
  const Deal({
    required this.puzzle,
    required this.mode,
    this.level = 0,
    this.dayNumber = 0,
    this.showBanner = false,
  });

  final Puzzle puzzle;
  final GameMode mode;

  /// Level number in [GameMode.endless]; 0 otherwise.
  final int level;

  /// Day number in [GameMode.daily]; 0 otherwise.
  final int dayNumber;

  /// Whether to pause on "the field grows wider" before this one.
  final bool showBanner;

  /// Levels where the ember count goes up (docs/PUZZLE_MATH.md section 4).
  static const bannerLevels = {4, 10, 20};

  static Deal daily([Day? day]) {
    final d = day ?? Day.today();
    return Deal(
      puzzle: dailyPuzzle(d.year, d.month, d.day),
      mode: GameMode.daily,
      dayNumber: d.number,
    );
  }

  static Deal endless(int level, {required int run}) => Deal(
        puzzle: levelPuzzle(level, run: run),
        mode: GameMode.endless,
        level: level,
        showBanner: bannerLevels.contains(level),
      );

  static Deal practice(PracticeLevel level, {required int run}) => Deal(
        puzzle: generate(level.spec, run * 7717 + level.index * 101 + 3),
        mode: GameMode.practice,
      );

  /// Whether running out of touches can happen at all.
  bool get limited => mode != GameMode.practice;
}
