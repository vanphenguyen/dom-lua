import 'package:material_ui/material_ui.dart';

/// Drives the two things that move on a board: the bloom of a newly found
/// ember, and the slow breath of the coals already found.
///
/// Honours the system's "reduce motion" setting. With it on, nothing animates
/// and the builder is called once with a settled picture: bloom finished,
/// breath held halfway. That is the right behaviour for anyone who asked the
/// phone to stop moving things, and it also lets a widget test settle, because
/// a repeating animation never finishes.
class EmberTicker extends StatefulWidget {
  const EmberTicker({
    super.key,
    required this.builder,
    this.bloomTrigger = 0,
  });

  /// Called with bloom (0 to 1) and breath (0 to 1 to 0).
  final Widget Function(BuildContext context, double bloom, double breath)
      builder;

  /// Change this to start a bloom. Any new value restarts it.
  final int bloomTrigger;

  /// One full breath. The bloom takes the first [bloomSlice] of it.
  static const cycle = Duration(milliseconds: 2600);
  static const bloom = Duration(milliseconds: 450);
  static final bloomSlice =
      bloom.inMilliseconds / cycle.inMilliseconds; // ≈ 0.173

  @override
  State<EmberTicker> createState() => _EmberTickerState();
}

class _EmberTickerState extends State<EmberTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: EmberTicker.cycle,
  );

  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MediaQuery is not readable in initState, so the decision lives here. It
    // also means the app reacts if the setting is changed while it is open.
    final still = MediaQuery.disableAnimationsOf(context);
    if (still == _still && (still || _anim.isAnimating)) return;
    _still = still;
    if (still) {
      _anim.stop();
    } else {
      _anim.repeat();
    }
  }

  @override
  void didUpdateWidget(EmberTicker old) {
    super.didUpdateWidget(old);
    if (!_still && old.bloomTrigger != widget.bloomTrigger) {
      _anim.forward(from: 0);
      if (!_anim.isAnimating) _anim.repeat();
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_still) return widget.builder(context, 1, 0.5);
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final v = _anim.value;
        return widget.builder(
          context,
          (v / EmberTicker.bloomSlice).clamp(0.0, 1.0),
          // 0 to 1 and back, so the coals swell and settle.
          (0.5 - (v - 0.5).abs()) * 2,
        );
      },
    );
  }
}
