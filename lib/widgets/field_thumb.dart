import 'package:material_ui/material_ui.dart';

import '../game/board.dart';
import '../theme.dart';

/// A finished field: the embers lit, the rest plain ash.
///
/// Used at two sizes. Large, it shows where today's embers were once the day
/// is over. Small, it shows what a practice size looks like, which says more
/// than "6×6" does to someone who has not played yet.
class FieldThumb extends CustomPainter {
  const FieldThumb({
    required this.size,
    required this.spots,
    this.spill = true,
  });

  /// Cells along one side.
  final int size;

  /// Cells holding an ember.
  final List<int> spots;

  /// Whether each ember throws light onto the cells around it. Switched off
  /// at thumbnail size, where the spill swamps the grid instead of lighting
  /// it.
  final bool spill;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final board = Board(size);
    final found = spots.toSet();
    final pitch = canvasSize.shortestSide / size;
    final gap = pitch * 0.09;
    final side = pitch - gap;

    for (var i = 0; i < board.cells; i++) {
      final rect = Rect.fromLTWH(
        board.col(i) * pitch + gap / 2,
        board.row(i) * pitch + gap / 2,
        side,
        side,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(side * 0.16)),
        Paint()..color = found.contains(i) ? Ash.cellOpen : Ash.cell,
      );
      if (!found.contains(i)) continue;

      final c = rect.center;
      if (spill) {
        final reach = side * 0.95;
        canvas.drawCircle(
          c,
          reach,
          Paint()
            ..shader = RadialGradient(
              colors: [
                Ash.ember.withValues(alpha: 0.42),
                Ash.ember.withValues(alpha: 0),
              ],
            ).createShader(Rect.fromCircle(center: c, radius: reach)),
        );
      }
      final r = side * 0.3;
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..shader = RadialGradient(
            colors: const [Ash.emberBright, Ash.ember, Ash.coal],
            stops: const [0, 0.55, 1],
          ).createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }
  }

  @override
  bool shouldRepaint(FieldThumb old) =>
      old.size != size || old.spots != spots || old.spill != spill;
}
