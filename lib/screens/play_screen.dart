import 'dart:async' show unawaited;

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../game/board.dart';
import '../game/calendar.dart';
import '../game/mode.dart';
import '../game/puzzle_gen.dart';
import '../game/round.dart';
import '../game/share_text.dart';
import '../game/solver.dart';
import '../l10n/app_localizations.dart';
import '../services/feedback.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';
import '../widgets/ember_ticker.dart';
import '../widgets/field_board.dart';

/// Playing one field, in any of the three modes.
class PlayScreen extends StatefulWidget {
  const PlayScreen({
    super.key,
    required this.mode,
    required this.store,
    this.practice = PracticeLevel.normal,
    this.runSeed,
  });

  final GameMode mode;
  final Store store;
  final PracticeLevel practice;

  /// Fixes which puzzles a run deals out. Normally null, which picks a fresh
  /// run from the clock so two runs in a row are not identical. A test passes
  /// a seed and can then work out the same puzzles with [levelPuzzle].
  @visibleForTesting
  final int? runSeed;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late Deal _deal;
  late Round _round;

  /// Bumped every time an ember is found, which starts its bloom.
  int _bloomTrigger = 0;

  int _level = 1;
  late int _run =
      widget.runSeed ?? (DateTime.now().millisecondsSinceEpoch & 0xFFFFF);
  bool _banner = false;
  bool _saved = false;
  Deduction? _deduction;
  Set<String> _wonMedals = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _deal = switch (widget.mode) {
      GameMode.daily => Deal.daily(),
      GameMode.endless => Deal.endless(_level, run: _run),
      GameMode.practice => Deal.practice(widget.practice, run: _run),
    };
    _round = Round(
      Board(_deal.puzzle.spec.size),
      _deal.puzzle.spots,
      _deal.puzzle.spec.moves,
    );
    _banner = _deal.showBanner;
    _saved = false;
    _deduction = null;
    _wonMedals = const {};
  }

  Future<void> _touch(int cell) async {
    final reading = _round.touch(cell);
    if (reading == null) return;

    // Redraw first, then buzz. Waiting on the platform's haptics before
    // showing the number would hold the picture back by a frame or two for
    // no reason, and the touch must feel immediate.
    setState(() {
      if (reading == 0) _bloomTrigger++;
    });
    unawaited(reading == 0 ? Cue.found(widget.store) : Cue.touch(widget.store));

    if (_round.over) await _finish();
  }

  Future<void> _finish() async {
    if (_saved) return;
    _saved = true;
    final s = widget.store;

    unawaited(_round.won ? Cue.won(s) : Cue.lost(s));

    if (_round.lost) {
      // How close the player was, for the line under "the ash went cold".
      _deduction = deduce(
        _round.board,
        _deal.puzzle.spec.spots,
        _round.touches,
      );
    }

    // Show the outcome before saving anything: writing to storage is the
    // slower half and the player should not wait on it.
    if (mounted) setState(() {});

    // Practice never touches the save file: it exists to be played freely.
    if (widget.mode == GameMode.practice) return;

    if (_round.won) {
      await s.addWin(
        movesUsed: _round.movesUsed,
        machineNeeded: _deal.puzzle.needed,
        spots: _deal.puzzle.spec.spots,
        everyTouchHit: _round.everyTouchHit,
      );
    }

    if (widget.mode == GameMode.daily) {
      await s.saveDaily(
        _deal.dayNumber,
        DailyResult(movesUsed: _round.movesUsed, won: _round.won),
      );
    } else if (_round.won) {
      await s.recordLevel(_level);
    }

    final won = await s.award(levelReached: _round.won ? _level : _level - 1);
    if (!mounted) return;
    setState(() => _wonMedals = {for (final m in won) m.name});
  }

  void _next() {
    setState(() {
      if (_round.won && widget.mode == GameMode.endless) {
        _level++;
      } else if (widget.mode == GameMode.endless) {
        _level = 1;
        _run++;
      } else {
        _run++;
      }
      _load();
    });
  }

  Future<void> _copy() async {
    final l = AppLocalizations.of(context);
    final day = Day.of(_deal.dayNumber);
    final text = shareText(
      header: l.shareHeader('${day.day}/${day.month}'),
      movesLine: _round.won
          ? l.shareMoves(_round.movesUsed, _deal.puzzle.spec.moves)
          : l.shareLost,
      puzzle: _deal.puzzle,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l.copiedResult),
        backgroundColor: Ash.cellOpen,
        duration: const Duration(milliseconds: 1400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: AshPainter(
              seed: _deal.puzzle.spots.first * 31 + _deal.puzzle.spec.size,
              glow: _round.won ? 1 : 0,
            ),
          ),
          if (_banner)
            _Banner(
              text: l.fieldWider,
              onDone: () => setState(() => _banner = false),
            )
          else
            SafeArea(child: _body(context, l)),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l) {
    return Column(
      children: [
        _TopBar(
          deal: _deal,
          round: _round,
          practice: widget.practice,
          onBack: () => Navigator.of(context).maybePop(),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: EmberTicker(
                bloomTrigger: _bloomTrigger,
                builder: (context, bloom, breath) => FieldBoard(
                  round: _round,
                  onTouch: _touch,
                  revealed: _round.lost
                      ? _deal.puzzle.spots
                          .where((s) => !_round.found.contains(s))
                          .toSet()
                      : const {},
                  pointAt: {...?_deduction?.spots},
                  ringFrom: _round.over || _round.touches.isEmpty
                      ? null
                      : _round.touches.last,
                  bloom: bloom,
                  breath: breath,
                ),
              ),
            ),
          ),
        ),
        _Footer(
          deal: _deal,
          round: _round,
          deduction: _deduction,
          medals: _wonMedals,
          onNext: _next,
          onCopy: widget.mode == GameMode.daily ? _copy : null,
          onHome: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.deal,
    required this.round,
    required this.practice,
    required this.onBack,
  });

  final Deal deal;
  final Round round;
  final PracticeLevel practice;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final title = switch (deal.mode) {
      GameMode.daily => l.modeDaily,
      GameMode.endless => l.levelLabel(deal.level),
      GameMode.practice => l.modePractice,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 16, 2),
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back),
            color: Ash.smoke,
            tooltip: l.backHome,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                Text(
                  l.boardLabel(round.board.size),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (deal.limited)
            _Counter(label: l.movesLeft, value: '${round.movesLeft}')
          else
            _Counter(label: l.embersLeft, value: '${round.spotsLeft}'),
          if (deal.limited) ...[
            const SizedBox(width: 18),
            _Counter(label: l.embersLeft, value: '${round.spotsLeft}'),
          ],
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

/// The pause before the ember count goes up.
class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.onDone});

  final String text;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const Key('banner'),
      behavior: HitTestBehavior.opaque,
      onTap: onDone,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.deal,
    required this.round,
    required this.deduction,
    required this.medals,
    required this.onNext,
    required this.onCopy,
    required this.onHome,
  });

  final Deal deal;
  final Round round;
  final Deduction? deduction;
  final Set<String> medals;
  final VoidCallback onNext;
  final Future<void> Function()? onCopy;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    // Keeps the board from jumping when the round ends.
    if (!round.over) return const SizedBox(height: 168);

    final beat = round.won && round.movesUsed < deal.puzzle.needed;
    // A floor, not a fixed height: the result lines are taller when the
    // player beat the machine, and taller again if they turned up the system
    // font size. A fixed 168 overflows in both cases.
    return Container(
      constraints: const BoxConstraints(minHeight: 168),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            round.won ? l.wonTitle : l.lostTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: round.won ? Ash.emberBright : Ash.smoke,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _detail(l),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: beat ? Ash.dawn : Ash.smoke,
                ),
          ),
          if (medals.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '+${medals.length}',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Ash.ember),
              ),
            ),
          // Not a Spacer: this Column has no ceiling now, so a flexible
          // child would have nothing to expand into.
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: const Key('next'),
                  // In the daily mode the label reads "back", so it has to go
                  // back. Calling onNext there dealt another round of a day
                  // that is meant to be played once.
                  onPressed: deal.mode == GameMode.daily ? onHome : onNext,
                  child: Text(_nextLabel(l)),
                ),
              ),
              if (onCopy != null) ...[
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  key: const Key('copy'),
                  onPressed: onCopy,
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: l.copyResult,
                  style: IconButton.styleFrom(
                    backgroundColor: Ash.cellOpen,
                    foregroundColor: Ash.text,
                    minimumSize: const Size(52, 52),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _detail(AppLocalizations l) {
    if (round.won) {
      final line = l.youVsMachine(round.movesUsed, deal.puzzle.needed);
      return round.movesUsed < deal.puzzle.needed
          ? '$line\n${l.beatMachineNote}'
          : line;
    }
    final d = deduction;
    if (d == null) return '';
    if (d.possibilities == 1) return l.lossDeducible;
    if (d.possibilities <= 4) return l.lossFewLeft(d.possibilities);
    return l.lossNotEnough;
  }

  String _nextLabel(AppLocalizations l) {
    if (deal.mode == GameMode.daily) return l.backHome;
    if (deal.mode == GameMode.practice) return l.playAgain;
    return round.won ? l.nextLevel : l.tryAgain;
  }
}
