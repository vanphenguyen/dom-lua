import 'dart:typed_data';

import 'board.dart';
import 'prng.dart';
import 'round.dart';

/// Placements of all the spots, packed `k` cells per placement.
class Candidates {
  Candidates._(this.k, this.data, this.count);

  final int k;
  final Uint8List data;
  final int count;

  List<int> at(int i) => data.sublist(i * k, i * k + k);

  /// Keeps the placements in which touching [cell] shows [reading], given
  /// that the spots marked in [found] were already found before the touch.
  Candidates keep(Board b, int cell, int reading, Uint8List found) {
    final t = b.table;
    final base = cell * b.cells;
    final out = _Buffer();
    var n = 0;
    for (var i = 0; i < count; i++) {
      final o = i * k;
      var best = b.size;
      for (var p = 0; p < k; p++) {
        final s = data[o + p];
        if (found[s] == 1) continue;
        final d = t[base + s];
        if (d < best) best = d;
      }
      if (best == reading) {
        out.addRange(data, o, o + k);
        n++;
      }
    }
    return Candidates._(k, out.take(), n);
  }
}

/// Every placement of [k] spots that agrees with [history], up to [limit].
///
/// Built straight from the touches instead of filtering all placements, so
/// a few touches into a 7×7 board it is cheap.
Candidates consistent(Board b, int k, List<Touch> history, {int limit = 1 << 30}) {
  final n = b.cells;
  final touched = Uint8List(n);
  final foundAt = <int, int>{};
  for (var i = 0; i < history.length; i++) {
    touched[history[i].cell] = 1;
    if (history[i].reading == 0) foundAt[history[i].cell] = i;
  }
  final found = foundAt.keys.toList()..sort();
  final m = k - found.length;
  if (m < 0) return Candidates._(k, Uint8List(0), 0);

  // Touches whose number is not yet explained by a spot found later on.
  final needCell = <int>[];
  final needDist = <int>[];
  for (var i = 0; i < history.length; i++) {
    final t = history[i];
    if (t.reading == 0) continue;
    var met = false;
    for (final f in found) {
      if (foundAt[f]! <= i) continue;
      final d = b.dist(t.cell, f);
      if (d < t.reading) return Candidates._(k, Uint8List(0), 0);
      if (d == t.reading) met = true;
    }
    if (!met) {
      needCell.add(t.cell);
      needDist.add(t.reading);
    }
  }
  // At most 16 numbers can be unexplained, so masks stay within 32 bits,
  // which matters for the web build.
  if (needCell.length > 30) return Candidates._(k, Uint8List(0), 0);
  final full = (1 << needCell.length) - 1;

  // Cells that can still hide a spot: untouched, and at least as far from
  // every touch as the number it showed.
  final allowed = <int>[];
  final masks = <int>[];
  for (var c = 0; c < n; c++) {
    if (touched[c] == 1) continue;
    var ok = true;
    for (final t in history) {
      if (t.reading > 0 && b.dist(t.cell, c) < t.reading) {
        ok = false;
        break;
      }
    }
    if (!ok) continue;
    var mask = 0;
    for (var q = 0; q < needCell.length; q++) {
      if (b.dist(needCell[q], c) == needDist[q]) mask |= 1 << q;
    }
    allowed.add(c);
    masks.add(mask);
  }

  final out = _Buffer();
  final pick = List<int>.filled(m, 0);
  var count = 0;
  void walk(int start, int depth, int mask) {
    if (depth == m) {
      if (mask != full) return;
      for (final f in found) {
        out.add(f);
      }
      for (final p in pick) {
        out.add(p);
      }
      count++;
      return;
    }
    for (var a = start; a <= allowed.length - (m - depth); a++) {
      pick[depth] = allowed[a];
      walk(a + 1, depth + 1, mask | masks[a]);
      if (count >= limit) return;
    }
  }

  walk(0, 0, 0);
  return Candidates._(k, out.take(), count);
}

/// What the player could have known when the touches ran out.
class Deduction {
  const Deduction(this.possibilities, this.spots);

  /// Placements still possible. Stops counting at 5.
  final int possibilities;

  /// The spots not yet found, when exactly one placement is left.
  final List<int>? spots;

  bool get solvable => possibilities == 1;
}

Deduction deduce(Board b, int k, List<Touch> history) {
  final c = consistent(b, k, history, limit: 5);
  if (c.count != 1) return Deduction(c.count, null);
  final found = {for (final t in history) if (t.reading == 0) t.cell};
  return Deduction(1, c.at(0).where((s) => !found.contains(s)).toList()..sort());
}

/// The machine player. At each step it touches the cell that splits the
/// remaining placements into the most even groups (smallest sum of squared
/// group sizes). See docs/PUZZLE_MATH.md section 3.
///
/// Its choice depends only on what it has seen, never on the answer, so the
/// count it reports is the same on every device. That count is shown to the
/// player and decides which daily puzzles are accepted: do not change this
/// class after release.
class Solver {
  Solver._();

  /// Above this many placements × cells, look at 12 random cells instead of
  /// all of them (section 5).
  static const fullScanBudget = 2000000;
  static const sampleCells = 12;

  /// Decisions taken with more placements than this are remembered, because
  /// they are the slow ones and the same for every puzzle of that size.
  static const _rememberFrom = 20000;
  static final Map<String, int> _plan = {};

  /// Touches the machine needs to find every spot in [spots].
  static int solve(Board b, List<int> spots) {
    final k = spots.length;
    final hidden = spots.toSet();
    final history = <Touch>[];
    final found = Uint8List(b.cells);
    final touched = Uint8List(b.cells);
    Candidates? cands;
    var key = '${b.size}/$k';

    while (true) {
      int? cell = cands == null ? _plan[key] : null;
      if (cell == null) {
        if (cands == null) {
          if (history.isEmpty) {
            cell = _opening(b, k);
          } else {
            cands = consistent(b, k, history);
          }
        }
        if (cands != null) {
          if (cands.count <= 1) return history.length + hidden.length;
          cell = _choose(b, cands, found, touched, _hash(key));
        }
        if ((cands == null || cands.count > _rememberFrom) && _plan.length < 20000) {
          _plan[key] = cell!;
        }
      }
      final r = b.reading(cell!, hidden);
      cands = cands?.keep(b, cell, r, found);
      touched[cell] = 1;
      history.add(Touch(cell, r));
      if (r == 0) {
        hidden.remove(cell);
        found[cell] = 1;
        if (hidden.isEmpty) return history.length;
      }
      key = '$key,$cell:$r';
    }
  }

  static int _choose(Board b, Candidates c, Uint8List found, Uint8List touched, int seed) {
    final n = b.cells;
    final k = c.k;
    final t = b.table;
    final data = c.data;
    var look = [for (var i = 0; i < n; i++) if (touched[i] == 0) i];
    if (c.count * look.length > fullScanBudget && look.length > sampleCells) {
      final rng = Prng(seed);
      final pool = look;
      look = [for (var i = 0; i < sampleCells; i++) pool.removeAt(rng.nextInt(pool.length))];
    }
    final hist = List<int>.filled(b.size + 1, 0);
    var bestCell = -1;
    var bestScore = 0;
    var bestHits = 0;
    for (final cell in look) {
      hist.fillRange(0, hist.length, 0);
      final base = cell * n;
      for (var i = 0; i < c.count; i++) {
        final o = i * k;
        var best = b.size;
        for (var p = 0; p < k; p++) {
          final s = data[o + p];
          if (found[s] == 1) continue;
          final d = t[base + s];
          if (d < best) best = d;
        }
        hist[best]++;
      }
      var score = 0;
      for (final h in hist) {
        score += h * h;
      }
      final hits = hist[0];
      if (bestCell < 0 ||
          score < bestScore ||
          (score == bestScore && (hits > bestHits || (hits == bestHits && cell < bestCell)))) {
        bestCell = cell;
        bestScore = score;
        bestHits = hits;
      }
    }
    return bestCell;
  }

  /// First touch, worked out by counting instead of listing placements:
  /// the number of placements whose nearest spot is `d` away from a cell is
  /// C(cells at least d away, k) − C(cells at least d+1 away, k).
  static int _opening(Board b, int k) {
    var bestCell = -1;
    var bestScore = 0;
    var bestHits = 0;
    for (var cell = 0; cell < b.cells; cell++) {
      final ring = List<int>.filled(b.size + 1, 0);
      for (var s = 0; s < b.cells; s++) {
        ring[b.dist(cell, s)]++;
      }
      var atLeast = 0;
      var above = 0; // C(cells farther than d, k)
      var score = 0;
      var hits = 0;
      for (var d = b.size; d >= 0; d--) {
        atLeast += ring[d];
        final c = _choose2(atLeast, k);
        final group = c - above;
        score += group * group;
        if (d == 0) hits = group;
        above = c;
      }
      if (bestCell < 0 || score < bestScore || (score == bestScore && hits > bestHits)) {
        bestCell = cell;
        bestScore = score;
        bestHits = hits;
      }
    }
    return bestCell;
  }

  static int _choose2(int n, int k) {
    if (k > n) return 0;
    var r = 1;
    for (var i = 0; i < k; i++) {
      r = r * (n - i) ~/ (i + 1);
    }
    return r;
  }

  static int _hash(String s) {
    var h = 17;
    for (final u in s.codeUnits) {
      h = (h * 31 + u) % 2147483647;
    }
    return h;
  }
}

/// A growable byte list.
class _Buffer {
  Uint8List _data = Uint8List(1024);
  int _len = 0;

  void add(int v) {
    if (_len == _data.length) _grow(_len + 1);
    _data[_len++] = v;
  }

  void addRange(Uint8List src, int from, int to) {
    final len = to - from;
    if (_len + len > _data.length) _grow(_len + len);
    _data.setRange(_len, _len + len, src, from);
    _len += len;
  }

  void _grow(int need) {
    var size = _data.length * 2;
    while (size < need) {
      size *= 2;
    }
    final next = Uint8List(size)..setRange(0, _len, _data);
    _data = next;
  }

  Uint8List take() => Uint8List.sublistView(_data, 0, _len);
}
