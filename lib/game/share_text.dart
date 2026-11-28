import 'board.dart';
import 'puzzle_gen.dart';

/// The text the "copy result" button puts on the clipboard.
///
/// Shows **where the embers were**, never the route the player took, so it
/// cannot spoil the day's field for whoever reads it
/// (docs/GAME_DESIGN.md, "Đồng tro hôm nay").
///
/// Emoji are deliberate here and nowhere else: this is plain text leaving the
/// app for a chat window, where emoji is the only formatting that survives.
/// Inside the app, icons are drawn, not typed (see CLAUDE.md, "Giao diện").
String shareText({
  required String header,
  required String movesLine,
  required Puzzle puzzle,
}) {
  final b = Board(puzzle.spec.size);
  final spots = puzzle.spots.toSet();
  final rows = <String>[];
  for (var r = 0; r < b.size; r++) {
    final row = StringBuffer();
    for (var c = 0; c < b.size; c++) {
      row.write(spots.contains(r * b.size + c) ? '🔥' : '⬛');
    }
    rows.add(row.toString());
  }
  return '$header\n$movesLine\n${rows.join('\n')}';
}
