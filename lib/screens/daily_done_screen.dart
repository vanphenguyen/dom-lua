import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import '../game/calendar.dart';
import '../game/puzzle_gen.dart';
import '../game/share_text.dart';
import '../l10n/app_localizations.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';
import '../widgets/field_thumb.dart';

/// What today's field looked like, for a day already played.
///
/// Tapping the daily card after finishing opens this instead of a fresh round.
/// One field a day only means something if the day cannot be played twice: a
/// replay would let a loss be turned into a win and a streak be repaired after
/// the fact (see Store.saveDaily).
class DailyDoneScreen extends StatelessWidget {
  const DailyDoneScreen({super.key, required this.store, required this.day});

  final Store store;
  final Day day;

  Future<void> _copy(BuildContext context) async {
    final l = AppLocalizations.of(context);
    final result = store.daily(day.number);
    if (result == null) return;
    final puzzle = dailyPuzzleOf(day.number);
    final text = shareText(
      header: l.shareHeader('${day.day}/${day.month}'),
      movesLine: result.won
          ? l.shareMoves(result.movesUsed, puzzle.spec.moves)
          : l.shareLost,
      puzzle: puzzle,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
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
    final text = Theme.of(context).textTheme;
    final result = store.daily(day.number);
    final puzzle = dailyPuzzleOf(day.number);
    final streak = store.streak(day.number);
    final beat = result != null &&
        result.won &&
        result.movesUsed < puzzle.needed;

    return Scaffold(
      appBar: AppBar(title: Text(l.modeDaily)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 808, glow: 0.6)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
              children: [
                Text(
                  l.dailyDoneTitle,
                  key: const Key('daily-done'),
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(l.dailyComeBack, style: text.bodyMedium),
                const SizedBox(height: 26),

                // Where the embers were, at the size they were played on.
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 260),
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: CustomPaint(
                        painter: FieldThumb(
                          size: puzzle.spec.size,
                          spots: puzzle.spots,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),

                if (result != null) ...[
                  Text(
                    result.won ? l.wonTitle : l.lostTitle,
                    style: text.titleLarge?.copyWith(
                      color: result.won ? Ash.emberBright : Ash.smoke,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    result.won
                        ? l.youVsMachine(result.movesUsed, puzzle.needed)
                        : l.shareLost,
                    style: text.bodyMedium?.copyWith(
                      color: beat ? Ash.dawn : Ash.smoke,
                    ),
                  ),
                  if (beat)
                    Text(
                      l.beatMachineNote,
                      style: text.bodyMedium?.copyWith(color: Ash.dawn),
                    ),
                ],
                if (streak > 0) ...[
                  const SizedBox(height: 14),
                  Text(
                    l.dailyStreak(streak),
                    style: text.titleMedium?.copyWith(color: Ash.ember),
                  ),
                ],

                const SizedBox(height: 28),
                FilledButton.icon(
                  key: const Key('copy'),
                  onPressed: () => _copy(context),
                  icon: const Icon(Icons.copy_rounded, size: 20),
                  label: Text(l.copyResult),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text(l.backHome),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
