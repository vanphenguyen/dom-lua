import 'dart:async' show unawaited;

import 'package:material_ui/material_ui.dart';

import '../game/calendar.dart';
import '../game/mode.dart';
import '../l10n/app_localizations.dart';
import '../services/feedback.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';
import 'daily_done_screen.dart';
import 'how_to_screen.dart';
import 'map_screen.dart';
import 'medals_screen.dart';
import 'play_screen.dart';
import 'practice_screen.dart';
import 'settings_screen.dart';

/// The three modes, plus the way in to everything else.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.onLanguage});

  final Store store;

  /// Called when the language changes, so the whole app can rebuild.
  final ValueChanged<String?> onLanguage;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // First run: show how to play before anything else, because the rule
    // takes one sentence and the game is unreadable without it.
    if (!widget.store.seenHowTo) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openHowTo());
    }
  }

  Future<void> _openHowTo() async {
    // Mark it seen without waiting: the screen should open straight away, and
    // if the write somehow fails the worst case is the player sees the rules
    // twice.
    unawaited(widget.store.setSeenHowTo());
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => HowToScreen(store: widget.store)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _go(Widget screen) async {
    unawaited(Cue.tap(widget.store));
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    // Records, the map and medals may all have moved on.
    await widget.store.reload();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = widget.store;
    final today = Day.today();
    final playedToday = s.daily(today.number) != null;
    final streak = s.streak(today.number);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 4242)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text(l.appTitle, style: Theme.of(context).textTheme.displaySmall),
                Text(l.tagline, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 22),

                _ModeCard(
                  key: const Key('mode-daily'),
                  title: l.modeDaily,
                  // Before playing, the card says what the mode is; after, it
                  // says there is a new field tomorrow.
                  subtitle: playedToday ? l.dailyComeBack : l.modeDailySub,
                  trailing: streak > 0 ? l.dailyStreak(streak) : null,
                  done: playedToday,
                  // A day already played opens its result, not a new round:
                  // see Store.saveDaily for why replaying must not count.
                  onTap: () => _go(
                    playedToday
                        ? DailyDoneScreen(store: s, day: today)
                        : PlayScreen(mode: GameMode.daily, store: s),
                  ),
                ),
                const SizedBox(height: 12),
                _ModeCard(
                  key: const Key('mode-endless'),
                  title: l.modeEndless,
                  subtitle: l.modeEndlessSub,
                  trailing: s.bestLevel > 0 ? l.levelLabel(s.bestLevel) : null,
                  onTap: () => _go(
                    PlayScreen(mode: GameMode.endless, store: s),
                  ),
                ),
                const SizedBox(height: 12),
                _ModeCard(
                  key: const Key('mode-practice'),
                  title: l.modePractice,
                  subtitle: l.modePracticeSub,
                  onTap: () => _go(PracticeScreen(store: s)),
                ),

                const SizedBox(height: 26),
                Row(
                  children: [
                    _SmallButton(
                      icon: Icons.calendar_month_rounded,
                      label: l.navMap,
                      onTap: () => _go(MapScreen(store: s)),
                    ),
                    const SizedBox(width: 10),
                    _SmallButton(
                      icon: Icons.local_fire_department_rounded,
                      label: l.navMedals,
                      onTap: () => _go(MedalsScreen(store: s)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _SmallButton(
                      icon: Icons.help_outline_rounded,
                      label: l.navHowTo,
                      onTap: () => _go(HowToScreen(store: s)),
                    ),
                    const SizedBox(width: 10),
                    _SmallButton(
                      icon: Icons.tune_rounded,
                      label: l.navSettings,
                      onTap: () => _go(
                        SettingsScreen(
                          store: s,
                          onLanguage: widget.onLanguage,
                        ),
                      ),
                    ),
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

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.done = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? trailing;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 16, 16),
        decoration: BoxDecoration(
          color: Ash.cellOpen.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(
              color: done ? Ash.coal : Ash.ember,
              width: done ? 3 : 4,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.headlineSmall),
                  const SizedBox(height: 2),
                  Text(subtitle, style: text.bodySmall),
                ],
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: text.titleMedium?.copyWith(color: Ash.dawn),
              ),
            const SizedBox(width: 6),
            Icon(
              done ? Icons.check_rounded : Icons.chevron_right_rounded,
              color: done ? Ash.coal : Ash.smoke,
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Ash.grain),
          ),
          child: Column(
            children: [
              Icon(icon, color: Ash.smoke, size: 22),
              const SizedBox(height: 4),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
