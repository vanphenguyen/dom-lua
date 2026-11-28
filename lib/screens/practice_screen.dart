import 'package:material_ui/material_ui.dart';

import '../game/mode.dart';
import '../l10n/app_localizations.dart';
import '../services/store.dart';
import '../theme.dart';
import '../widgets/ash_painter.dart';
import '../widgets/field_thumb.dart';
import 'play_screen.dart';

/// Ember positions for the little picture beside each level.
///
/// Decoration, not a puzzle: it says "this is how big 7×7 with five embers
/// looks", which means more to a newcomer than the words do. Hand-picked and
/// fixed rather than generated, because generating a puzzle has to solve
/// candidates and would stall the screen while it opened.
const _thumbSpots = {
  PracticeLevel.easy: [6, 18],
  PracticeLevel.normal: [7, 21, 32],
  PracticeLevel.hard: [3, 14, 24, 31],
  PracticeLevel.veryHard: [8, 18, 30, 38, 44],
};

/// Pick a size for practice. No limit on touches, nothing recorded.
///
/// This mode exists for two reasons: a newcomer needs to touch freely before
/// the rule makes sense, and a regular wants to try an approach without
/// risking a record (docs/GAME_DESIGN.md).
class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final labels = {
      PracticeLevel.easy: l.practiceEasy,
      PracticeLevel.normal: l.practiceNormal,
      PracticeLevel.hard: l.practiceHard,
      PracticeLevel.veryHard: l.practiceVeryHard,
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.modePractice)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: AshPainter(seed: 919)),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                // On a tablet, four text rows stacked at the top of a very
                // wide screen leave most of it bare. Two columns of taller
                // cards, each showing its field full width, fills the space
                // and makes the sizes easier to compare side by side.
                final wide = box.maxWidth > 620;

                final cards = [
                  for (final level in PracticeLevel.values)
                    _LevelCard(
                      key: Key('practice-${level.name}'),
                      title: labels[level]!,
                      detail: '${level.size}×${level.size}  ·  '
                          '${l.practiceSpots(level.spots)}',
                      size: level.size,
                      spots: _thumbSpots[level]!,
                      stacked: wide,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => PlayScreen(
                            mode: GameMode.practice,
                            store: store,
                            practice: level,
                          ),
                        ),
                      ),
                    ),
                ];

                return ListView(
                  padding: EdgeInsets.fromLTRB(wide ? 40 : 20, 8, wide ? 40 : 20, 24),
                  children: [
                    Text(l.modePracticeSub,
                        style: Theme.of(context).textTheme.bodyMedium),
                    SizedBox(height: wide ? 26 : 18),
                    if (wide)
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 20,
                        crossAxisSpacing: 20,
                        // Taller than wide: the field is a square with two
                        // lines of text under it.
                        childAspectRatio: 0.82,
                        children: cards,
                      )
                    else
                      for (final card in cards) ...[
                        card,
                        const SizedBox(height: 10),
                      ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One practice level to choose from.
///
/// Two shapes of the same card: a row on a phone, where height is scarce, and
/// the field above the words on a tablet, where it is not.
class _LevelCard extends StatelessWidget {
  const _LevelCard({
    super.key,
    required this.title,
    required this.detail,
    required this.size,
    required this.spots,
    required this.stacked,
    required this.onTap,
  });

  final String title;
  final String detail;
  final int size;
  final List<int> spots;
  final bool stacked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: stacked
            ? const EdgeInsets.all(18)
            : const EdgeInsets.fromLTRB(18, 14, 14, 14),
        decoration: BoxDecoration(
          color: Ash.cellOpen.withValues(alpha: 0.86),
          borderRadius: BorderRadius.circular(stacked ? 18 : 14),
        ),
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The field as big as the card allows: this is what makes
                  // the sizes tell themselves apart at a glance.
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: CustomPaint(
                          painter: FieldThumb(size: size, spots: spots),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(title, style: text.titleLarge),
                  Text(detail, style: text.bodySmall),
                ],
              )
            : Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: text.titleLarge),
                        Text(detail, style: text.bodySmall),
                      ],
                    ),
                  ),
                  // No spill at this size: the glow would swamp a 52-pixel
                  // grid rather than light it.
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: CustomPaint(
                      painter:
                          FieldThumb(size: size, spots: spots, spill: false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.chevron_right_rounded, color: Ash.smoke),
                ],
              ),
      ),
    );
  }
}
