import 'package:material_ui/material_ui.dart';

import '../game/board.dart';
import '../game/round.dart';
import '../theme.dart';
import 'ash_painter.dart';

/// The board: a square of ash cells the player touches.
///
/// Drawing order follows docs/GAME_DESIGN.md: the ember bloom matters most,
/// then the number, then the ring that shows the distance, then the ash.
class FieldBoard extends StatelessWidget {
  const FieldBoard({
    super.key,
    required this.round,
    required this.onTouch,
    this.revealed = const {},
    this.pointAt = const {},
    this.ringFrom,
    this.bloom = 1,
    this.breath = 0,
  });

  final Round round;
  final ValueChanged<int> onTouch;

  /// Embers to show as unfound, after a loss.
  final Set<int> revealed;

  /// Cells to outline, for "this could already be worked out".
  final Set<int> pointAt;

  /// The touch whose ring is on show; null hides it.
  final Touch? ringFrom;

  /// Progress of the newest ember's bloom, 0 to 1.
  final double bloom;

  /// Slow cycle that keeps settled coals breathing.
  final double breath;

  @override
  Widget build(BuildContext context) {
    final b = round.board;
    return LayoutBuilder(
      builder: (context, c) {
        final side = c.biggest.shortestSide;
        final cell = side / b.size;
        return SizedBox(
          width: side,
          height: side,
          child: Stack(
            children: [
              for (var i = 0; i < b.cells; i++)
                Positioned(
                  left: b.col(i) * cell,
                  top: b.row(i) * cell,
                  width: cell,
                  height: cell,
                  child: _Cell(
                    index: i,
                    size: cell,
                    round: round,
                    onTouch: onTouch,
                    revealed: revealed.contains(i),
                    pointedAt: pointAt.contains(i),
                    onRing: _onRing(b, i),
                    bloom: _isNewest(i) ? bloom : 1,
                    breath: breath,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// Whether cell [i] sits exactly as far from the ringed touch as the number
  /// it showed: the square of cells where an ember could be.
  bool _onRing(Board b, int i) {
    final from = ringFrom;
    if (from == null || from.reading == 0) return false;
    return b.dist(from.cell, i) == from.reading;
  }

  bool _isNewest(int i) {
    final t = round.touches;
    return t.isNotEmpty && t.last.cell == i && t.last.reading == 0;
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.index,
    required this.size,
    required this.round,
    required this.onTouch,
    required this.revealed,
    required this.pointedAt,
    required this.onRing,
    required this.bloom,
    required this.breath,
  });

  final int index;
  final double size;
  final Round round;
  final ValueChanged<int> onTouch;
  final bool revealed;
  final bool pointedAt;
  final bool onRing;
  final double bloom;
  final double breath;

  @override
  Widget build(BuildContext context) {
    final found = round.found.contains(index);
    final touch = round.touchAt(index);
    final gap = size * 0.055;

    return GestureDetector(
      key: Key('cell-$index'),
      behavior: HitTestBehavior.opaque,
      onTap: round.over ? null : () => onTouch(index),
      child: Padding(
        padding: EdgeInsets.all(gap),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: found
                ? Ash.cellOpen
                : touch != null
                    ? Ash.cellOpen
                    : Ash.cell,
            borderRadius: BorderRadius.circular(size * 0.14),
            border: _border(),
            boxShadow: touch == null && !found
                ? [
                    // A thin lip of light along the top edge, so untouched ash
                    // reads as a raised surface rather than a flat tile.
                    BoxShadow(
                      color: Ash.grain.withValues(alpha: 0.5),
                      offset: const Offset(0, -0.6),
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          child: Center(child: _content(context, found, touch)),
        ),
      ),
    );
  }

  BoxBorder? _border() {
    if (pointedAt) {
      return Border.all(color: Ash.emberBright, width: size * 0.05);
    }
    if (onRing) {
      return Border.all(
        color: Ash.ember.withValues(alpha: 0.55),
        width: size * 0.035,
      );
    }
    return null;
  }

  Widget _content(BuildContext context, bool found, Touch? touch) {
    if (found) {
      return CustomPaint(
        painter: EmberBloom(t: bloom, breath: breath),
        size: Size.square(size),
      );
    }
    if (revealed) {
      // An ember the player never reached: outlined, not lit.
      return Icon(
        Icons.circle_outlined,
        size: size * 0.34,
        color: Ash.coal.withValues(alpha: 0.85),
      );
    }
    if (touch != null) {
      return Text(
        '${touch.reading}',
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: size * 0.44,
          fontWeight: readingWeight(touch.reading),
          color: readingColor(touch.reading, round.board.size),
          height: 1,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
