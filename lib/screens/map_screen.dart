import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';

import '../game/calendar.dart';
import '../game/puzzle_gen.dart';
import '../l10n/app_localizations.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';

/// The map of the field: every day played, drawn as the embers of that day.
///
/// This is the long game (docs/GAME_DESIGN.md, "Bản đồ đồng tro"). Each square
/// shows where that day's embers actually were, so the month fills with
/// puzzles the player really solved. A lit square never goes dark again.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.store});

  final Store store;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late Day _month = Day.today().firstOfMonth;

  @override
  void initState() {
    super.initState();
    _warm(_month);
  }

  /// Works out this month's embers a couple of days at a time, so the tiles
  /// fill in without the screen stalling. Only played days are drawn, so only
  /// those are worth the work.
  void _warm(Day month) {
    final played = [
      for (final d in month.monthDays())
        if (d.number >= 1 && widget.store.daily(d.number) != null) d.number,
    ];
    if (played.isEmpty) return;
    unawaited(
      warmDailyCache(played.first, played.last).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  void _goToMonth(Day month) {
    setState(() => _month = month);
    _warm(month);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.store;
    final days = _month.monthDays();
    final today = Day.today().number;
    final canGoForward = !_month.isSameMonthAsToday;
    // The game starts on day 1; there is nothing to look at before it.
    final canGoBack = _month.firstOfMonth.number > 1;

    return Scaffold(
      appBar: AppBar(title: Text(l.mapTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 1515)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: canGoBack
                          ? () => _goToMonth(_month.addMonths(-1))
                          : null,
                      icon: const Icon(Icons.chevron_left_rounded),
                      color: Ash.smoke,
                      tooltip: l.prevMonth,
                    ),
                    Expanded(
                      child: Text(
                        l.monthTitle(
                          l.monthName('${_month.month}'),
                          _month.year,
                        ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      onPressed: canGoForward
                          ? () => _goToMonth(_month.addMonths(1))
                          : null,
                      icon: const Icon(Icons.chevron_right_rounded),
                      color: Ash.smoke,
                      tooltip: l.nextMonth,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                _WeekdayRow(),
                const SizedBox(height: 6),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  children: [
                    for (var i = 0; i < _month.leadingBlanks; i++)
                      const SizedBox.shrink(),
                    for (final d in days)
                      _DayTile(
                        day: d,
                        result: d.number >= 1 ? s.daily(d.number) : null,
                        future: d.number > today,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                if (s.daysPlayed == 0)
                  Text(l.mapEmpty,
                      style: Theme.of(context).textTheme.bodyMedium)
                else
                  Text(
                    l.mapDaysWon(s.daysWon, s.daysPlayed),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                const SizedBox(height: 14),
                _Legend(
                  items: [
                    (Ash.emberBright, l.mapLegendBeat),
                    (Ash.ember, l.mapLegendWon),
                    (Ash.coal, l.mapLegendLost),
                    (Ash.cell, l.mapLegendEmpty),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekdayRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = [
      l.weekdayShortMon,
      l.weekdayShortTue,
      l.weekdayShortWed,
      l.weekdayShortThu,
      l.weekdayShortFri,
      l.weekdayShortSat,
      l.weekdayShortSun,
    ];
    return Row(
      children: [
        for (final n in names)
          Expanded(
            child: Text(
              n,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// One day: the embers of that day, lit according to how it went.
class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.result,
    required this.future,
  });

  final Day day;
  final DailyResult? result;
  final bool future;

  @override
  Widget build(BuildContext context) {
    final played = result != null;
    final won = result?.won ?? false;
    // Where the embers were comes back from the day number, so the tile draws
    // the real layout without it ever being stored.
    //
    // Only what is already worked out, never generated here: generating is a
    // search that costs up to 21 ms, and a month of tiles doing it during
    // layout stalled the screen for a fifth of a second. _warm fills the
    // month in the background and the tiles light up as it goes.
    final puzzle = played ? cachedDailyPuzzle(day.number) : null;
    final beat =
        played && won && puzzle != null && result!.movesUsed < puzzle.needed;

    final Color ink;
    if (!played) {
      ink = Ash.cell;
    } else if (beat) {
      ink = Ash.emberBright;
    } else if (won) {
      ink = Ash.ember;
    } else {
      ink = Ash.coal;
    }

    return Tooltip(
      message: '${day.day}',
      child: Container(
        decoration: BoxDecoration(
          color: played
              ? Ash.cellOpen
              : Ash.deep.withValues(alpha: future ? 0.3 : 0.6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: played ? ink.withValues(alpha: 0.5) : Ash.grain,
            width: played ? 1.2 : 0.8,
          ),
        ),
        child: Stack(
          children: [
            if (puzzle != null)
              Positioned.fill(
                // Keyed so a test can prove the embers really arrive: the
                // tile draws only what the cache already holds, so a broken
                // warm-up would leave every tile blank and still look fine in
                // a screenshot.
                key: Key('spark-${day.number}'),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: CustomPaint(
                    painter: _SparkGrid(
                      size: puzzle.spec.size,
                      spots: puzzle.spots,
                      color: ink,
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 3,
              bottom: 1,
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: played
                      ? Ash.text.withValues(alpha: 0.55)
                      : Ash.smoke.withValues(alpha: future ? 0.3 : 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The day's embers as dots on their own little grid.
class _SparkGrid extends CustomPainter {
  const _SparkGrid({
    required this.size,
    required this.spots,
    required this.color,
  });

  final int size;
  final List<int> spots;
  final Color color;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final step = canvasSize.width / size;
    final r = (step * 0.3).clamp(0.9, 2.4);
    final paint = Paint()..color = color;
    for (final s in spots) {
      final cx = (s % size + 0.5) * step;
      final cy = (s ~/ size + 0.5) * (canvasSize.height / size);
      canvas.drawCircle(Offset(cx, cy), r, paint);
    }
  }

  @override
  bool shouldRepaint(_SparkGrid old) =>
      old.size != size || old.color != color || old.spots != spots;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.items});

  final List<(Color, String)> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        for (final (color, label) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
      ],
    );
  }
}
