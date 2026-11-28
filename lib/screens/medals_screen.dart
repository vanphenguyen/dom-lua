import 'package:material_ui/material_ui.dart';

import '../game/calendar.dart';
import '../game/medal.dart';
import '../l10n/app_localizations.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';

/// Records and the ten medals.
class MedalsScreen extends StatelessWidget {
  const MedalsScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final earned = store.medals;
    final today = Day.today();

    return Scaffold(
      appBar: AppBar(title: Text(l.medalsTitle)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 2727)),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: l.statBestLevel,
                        value: '${store.bestLevel}',
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        label: l.statStreak,
                        value: '${store.streak(today.number)}',
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        label: l.statDaysWon,
                        value: '${store.daysWon}',
                      ),
                    ),
                    Expanded(
                      child: _Stat(
                        label: l.statBeatMachine,
                        value: '${store.beatMachineCount}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  l.medalsEarned(earned.length, Medal.values.length),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                for (final m in Medal.values) ...[
                  _MedalRow(
                    medal: m,
                    won: earned.contains(m),
                    title: medalTitle(l, m),
                    how: medalHow(l, m),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Name of a medal in the current language.
String medalTitle(AppLocalizations l, Medal m) => switch (m) {
      Medal.firstEmber => l.medalFirstEmber,
      Medal.bareHanded => l.medalBareHanded,
      Medal.beatMachine => l.medalBeatMachine,
      Medal.beatMachineThrice => l.medalBeatMachineThrice,
      Medal.weekStreak => l.medalWeekStreak,
      Medal.monthFilled => l.medalMonthFilled,
      Medal.levelTen => l.medalLevelTen,
      Medal.levelTwenty => l.medalLevelTwenty,
      Medal.levelThirty => l.medalLevelThirty,
      Medal.fiveEmbers => l.medalFiveEmbers,
    };

/// What it takes to win a medal.
String medalHow(AppLocalizations l, Medal m) => switch (m) {
      Medal.firstEmber => l.medalFirstEmberHow,
      Medal.bareHanded => l.medalBareHandedHow,
      Medal.beatMachine => l.medalBeatMachineHow,
      Medal.beatMachineThrice => l.medalBeatMachineThriceHow,
      Medal.weekStreak => l.medalWeekStreakHow,
      Medal.monthFilled => l.medalMonthFilledHow,
      Medal.levelTen => l.medalLevelTenHow,
      Medal.levelTwenty => l.medalLevelTwentyHow,
      Medal.levelThirty => l.medalLevelThirtyHow,
      Medal.fiveEmbers => l.medalFiveEmbersHow,
    };

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: Theme.of(context).textTheme.headlineMedium),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _MedalRow extends StatelessWidget {
  const _MedalRow({
    required this.medal,
    required this.won,
    required this.title,
    required this.how,
  });

  final Medal medal;
  final bool won;
  final String title;
  final String how;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      key: Key('medal-${medal.name}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: won
            ? Ash.cellOpen.withValues(alpha: 0.9)
            : Ash.deep.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: won ? Border.all(color: Ash.ember.withValues(alpha: 0.4)) : null,
      ),
      child: Row(
        children: [
          // Won medals get a lit coal, unwon ones a cold outline. No emoji,
          // no sparkles: see CLAUDE.md, "Giao diện".
          SizedBox(
            width: 30,
            height: 30,
            child: won
                ? CustomPaint(
                    painter: const EmberBloom(t: 1, breath: 0.45),
                    size: const Size.square(30),
                  )
                : Center(
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Ash.grain, width: 1.4),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleMedium?.copyWith(
                    color: won ? Ash.text : Ash.smoke,
                  ),
                ),
                Text(how, style: text.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
