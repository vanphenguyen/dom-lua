import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';

import '../game/board.dart';
import '../game/round.dart';
import '../l10n/app_localizations.dart';
import '../services/feedback.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';
import '../widgets/ember_ticker.dart';
import '../widgets/field_board.dart';

/// How to play: three lines, and a real board to try it on.
///
/// The board here is fixed, not generated, so the three lines always describe
/// exactly what the player is looking at.
class HowToScreen extends StatefulWidget {
  const HowToScreen({super.key, required this.store});

  final Store store;

  @override
  State<HowToScreen> createState() => _HowToScreenState();
}

class _HowToScreenState extends State<HowToScreen> {
  /// A 5×5 field with two embers, picked by hand: far apart, neither on an
  /// edge, so the first touch anywhere gives a number worth reading.
  static const _size = 5;
  static const _spots = [6, 18];

  /// No limit on touches here: the whole board is always enough.
  late Round _round = _fresh();
  int _bloomTrigger = 0;

  static Round _fresh() => Round(Board(_size), _spots, _size * _size);

  void _touch(int cell) {
    final reading = _round.touch(cell);
    if (reading == null) return;
    // Redraw first, buzz after: see the note in play_screen.dart.
    setState(() {
      if (reading == 0) _bloomTrigger++;
    });
    unawaited(reading == 0 ? Cue.found(widget.store) : Cue.touch(widget.store));
  }

  void _reset() => setState(() => _round = _fresh());

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(l.howToTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 606)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _Step(number: 1, text: l.howToStep1),
                _Step(number: 2, text: l.howToStep2),
                _Step(number: 3, text: l.howToStep3),
                const SizedBox(height: 14),
                Text(l.howToTryIt, style: text.titleMedium),
                const SizedBox(height: 10),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: EmberTicker(
                        bloomTrigger: _bloomTrigger,
                        builder: (context, bloom, breath) => FieldBoard(
                          round: _round,
                          onTouch: _touch,
                          ringFrom: _round.touches.isEmpty
                              ? null
                              : _round.touches.last,
                          bloom: bloom,
                          breath: breath,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                if (_round.won)
                  Center(
                    child: TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: Text(l.playAgain),
                    ),
                  ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Ash.cellOpen.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: const Border(
                      left: BorderSide(color: Ash.dawn, width: 3),
                    ),
                  ),
                  child: Text(l.howToNoGuess, style: text.bodyMedium),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  key: const Key('how-to-done'),
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l.howToDone),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Ash.ember.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Ash.emberBright),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
          ),
        ],
      ),
    );
  }
}
