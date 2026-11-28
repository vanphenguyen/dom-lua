import 'dart:typed_data';

/// A square board. Cells are numbered 0 .. size*size-1, row by row.
///
/// The number a touch reveals is the king-move (Chebyshev) distance to the
/// nearest spot that has not been found yet. See docs/PUZZLE_MATH.md.
/// Changing the distance changes every puzzle ever generated.
class Board {
  Board._(this.size)
      : cells = size * size,
        _dist = Uint8List(size * size * size * size) {
    for (var a = 0; a < cells; a++) {
      for (var b = 0; b < cells; b++) {
        final dr = (a ~/ size - b ~/ size).abs();
        final dc = (a % size - b % size).abs();
        _dist[a * cells + b] = dr > dc ? dr : dc;
      }
    }
  }

  static final Map<int, Board> _cache = {};

  /// One shared board per size, so the distance table is built once.
  factory Board(int size) => _cache.putIfAbsent(size, () => Board._(size));

  final int size;
  final int cells;
  final Uint8List _dist;

  /// The whole distance table, `table[a * cells + b]`. For the solver's
  /// inner loops, which cannot afford a method call per lookup.
  Uint8List get table => _dist;

  /// King-move distance between two cells.
  int dist(int a, int b) => _dist[a * cells + b];

  /// What touching [cell] shows when [spots] are the spots still hidden.
  /// Zero means [cell] is one of them.
  int reading(int cell, Iterable<int> spots) {
    var best = size; // larger than any real distance
    for (final s in spots) {
      final d = _dist[cell * cells + s];
      if (d < best) best = d;
    }
    return best;
  }

  int row(int cell) => cell ~/ size;
  int col(int cell) => cell % size;
}
