import 'board.dart';

/// One touch and the number it showed.
class Touch {
  const Touch(this.cell, this.reading);

  final int cell;
  final int reading;

  @override
  String toString() => 'Touch($cell -> $reading)';
}

/// One puzzle being played. Holds no clock: it only counts touches.
class Round {
  Round(this.board, Iterable<int> spots, this.moves)
      : spots = List.unmodifiable(spots.toList()..sort()) {
    assert(this.spots.isNotEmpty);
  }

  final Board board;

  /// Where the spots really are, sorted.
  final List<int> spots;

  /// Touches allowed.
  final int moves;

  final List<Touch> touches = [];
  final Set<int> _found = {};
  final Set<int> _touched = {};

  Set<int> get found => Set.unmodifiable(_found);
  int get movesUsed => touches.length;
  int get movesLeft => moves - touches.length;
  int get spotsLeft => spots.length - _found.length;
  bool get won => _found.length == spots.length;
  bool get lost => !won && movesLeft <= 0;
  bool get over => won || lost;

  bool wasTouched(int cell) => _touched.contains(cell);

  /// The touch spent on [cell], or null if it was never touched. Read-only
  /// lookup for the board widget; it changes no state.
  Touch? touchAt(int cell) {
    if (!_touched.contains(cell)) return null;
    for (final t in touches) {
      if (t.cell == cell) return t;
    }
    return null;
  }

  /// Touches [cell]. Returns the number it shows, or null when the touch does
  /// not count (cell touched before, or the round is over).
  int? touch(int cell) {
    if (over || cell < 0 || cell >= board.cells || _touched.contains(cell)) {
      return null;
    }
    final hidden = spots.where((s) => !_found.contains(s));
    final r = board.reading(cell, hidden);
    touches.add(Touch(cell, r));
    _touched.add(cell);
    if (r == 0) _found.add(cell);
    return r;
  }

  /// Touches that landed on a spot, as a share of all touches so far.
  /// "Tay không" medal: every touch hit a spot.
  bool get everyTouchHit => touches.isNotEmpty && touches.every((t) => t.reading == 0);
}
