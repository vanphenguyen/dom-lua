import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../game/prng.dart';
import '../theme.dart';

/// The field behind the board: ash, a few coals still breathing, thin smoke,
/// and a band of dawn low on the far side.
///
/// Built from many thin layers rather than one gradient, the way
/// `glass_painter.dart` in Rót Đầy builds glass. Every speck comes from [Prng]
/// with a fixed seed, so the field looks the same each time it is painted and
/// never flickers between frames.
class AshPainter extends CustomPainter {
  const AshPainter({required this.seed, this.glow = 0});

  /// Fixes where the specks fall. Same seed, same field.
  final int seed;

  /// 0 to 1. Warms the whole field when a round is won.
  final double glow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rng = Prng(seed);

    // 1. Night overhead, falling to a warmer floor.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Ash.night, Ash.deep, Color(0xFF332A26)],
          stops: [0, 0.62, 1],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    // 2. Dawn on the horizon: a wide, very soft band about a third down.
    final horizon = h * 0.34;
    canvas.drawRect(
      Rect.fromLTWH(0, horizon - h * 0.16, w, h * 0.22),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Ash.dawn.withValues(alpha: 0),
            Ash.dawn.withValues(alpha: 0.13 + 0.07 * glow),
            Ash.dawn.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromLTWH(0, horizon - h * 0.16, w, h * 0.22),
        ),
    );

    // 3. The far bank: one low, soft ridge so the field has a far side.
    final ridge = Path()..moveTo(0, horizon);
    for (var x = 0.0; x <= w; x += w / 14) {
      ridge.lineTo(x, horizon - 5 + rng.range(-3.5, 3.5));
    }
    ridge
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ridge, Paint()..color = const Color(0xFF2A2320));

    // 4. Ash grain: small specks, denser towards the bottom where the ash is
    // deeper. Two passes, light over dark, so the surface reads as powder.
    for (var pass = 0; pass < 2; pass++) {
      final light = pass == 1;
      final paint = Paint()
        ..color = (light ? Ash.grain : Ash.night).withValues(
          alpha: light ? 0.3 : 0.38,
        );
      final count = (w * h / 2600).clamp(60, 420).round();
      for (var i = 0; i < count; i++) {
        final x = rng.next() * w;
        // Bias downwards: squaring pushes points towards 1.
        final t = rng.next();
        final y = horizon + (h - horizon) * t * t;
        canvas.drawCircle(Offset(x, y), rng.range(0.4, 1.5), paint);
      }
    }

    // 5. Coals still breathing under the ash: a handful of warm blurs.
    for (var i = 0; i < 7; i++) {
      final x = rng.range(w * 0.05, w * 0.95);
      final t = rng.next();
      final y = horizon + (h - horizon) * (0.25 + 0.7 * t);
      final r = rng.range(h * 0.03, h * 0.075);
      final heat = rng.range(0.05, 0.14) + 0.06 * glow;
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Ash.coal.withValues(alpha: heat),
              Ash.coal.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(x, y), radius: r)),
      );
    }

    // 6. Smoke: three slow, thin ribbons. Drawn last and kept faint, because
    // this is the layer that most easily tips the picture into looking fake.
    for (var i = 0; i < 3; i++) {
      final x0 = rng.range(w * 0.15, w * 0.85);
      final top = horizon - rng.range(h * 0.06, h * 0.16);
      final sway = rng.range(8, 20);
      final path = Path()..moveTo(x0, h * 0.95);
      var y = h * 0.95;
      var k = 0;
      while (y > top) {
        y -= h * 0.06;
        final dir = k.isEven ? 1 : -1;
        path.quadraticBezierTo(
          x0 + dir * sway,
          y + h * 0.03,
          x0 + dir * sway * 0.35,
          y,
        );
        k++;
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = rng.range(0.7, 1.5)
          ..color = Ash.smoke.withValues(alpha: rng.range(0.05, 0.1))
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(AshPainter old) =>
      old.seed != seed || (old.glow - glow).abs() > 0.01;
}

/// One ember, mid-bloom. [t] runs 0 to 1.
///
/// Fire climbs out of the ash, throws light on the squares around it, then
/// settles into a coal that keeps breathing. Drawn in a square cell.
class EmberBloom extends CustomPainter {
  const EmberBloom({required this.t, required this.breath});

  /// Progress of the bloom, 0 to 1.
  final double t;

  /// Slow 0..1..0 cycle that keeps the settled coal alive.
  final double breath;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide / 2;
    final e = Curves.easeOutCubic.transform(t.clamp(0.0, 1.0));

    // Light thrown past the cell, strongest early then easing off.
    final spill = (1 - e) * 0.55 + 0.25 + 0.1 * breath;
    canvas.drawCircle(
      c,
      r * (1.15 + 0.5 * e),
      Paint()
        ..shader = RadialGradient(
          colors: [
            Ash.ember.withValues(alpha: 0.4 * spill),
            Ash.ember.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: c, radius: r * (1.15 + 0.5 * e)),
        ),
    );

    // The coal itself.
    final coreR = r * (0.3 + 0.26 * e);
    canvas.drawCircle(
      c,
      coreR,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.lerp(Ash.emberBright, const Color(0xFFFFF0D2), breath * 0.5)!,
            Ash.ember,
            Ash.coal,
          ],
          stops: const [0, 0.5, 1],
        ).createShader(Rect.fromCircle(center: c, radius: coreR)),
    );

    // Specks of ash thrown up, only while the bloom is young.
    if (e < 0.9) {
      final rng = Prng(7);
      final fade = 1 - e / 0.9;
      for (var i = 0; i < 9; i++) {
        final a = rng.next() * math.pi * 2;
        final d = r * (0.35 + 1.1 * e) * rng.range(0.6, 1.0);
        canvas.drawCircle(
          c + Offset(math.cos(a) * d, math.sin(a) * d * 0.8),
          rng.range(0.6, 1.7) * fade,
          Paint()..color = Ash.emberBright.withValues(alpha: 0.5 * fade),
        );
      }
    }
  }

  @override
  bool shouldRepaint(EmberBloom old) => old.t != t || old.breath != breath;
}
