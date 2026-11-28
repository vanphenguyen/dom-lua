import 'package:emberfield/app.dart';
import 'package:emberfield/game/board.dart';
import 'package:emberfield/game/mode.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/screens/how_to_screen.dart';
import 'package:emberfield/screens/play_screen.dart';
import 'package:emberfield/services/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A store backed by an empty, in-memory SharedPreferences.
Future<Store> freshStore([Map<String, Object> seed = const {}]) async {
  SharedPreferences.setMockInitialValues(Map.of(seed));
  return Store.load();
}

/// Turns on the system "reduce motion" setting for one test.
///
/// The coals breathe on a loop that never ends, so `pumpAndSettle` would wait
/// for ever. With reduce motion on, [EmberTicker] paints one settled frame
/// instead, which is also what a player who asked the phone to stop moving
/// things gets. Tests that are about the animation itself leave it off.
void stillMotion(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

/// Reads the number next to a label in the top bar.
int counterNamed(WidgetTester tester, String label) {
  final column = tester.widget<Column>(
    find.ancestor(
      of: find.text(label),
      matching: find.byType(Column),
    ).first,
  );
  final value = column.children.whereType<Text>().first.data!;
  return int.parse(value);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('home shows the three modes', (tester) async {
    final store = await freshStore({'seenHowTo': true});
    await tester.pumpWidget(EmberApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mode-daily')), findsOneWidget);
    expect(find.byKey(const Key('mode-endless')), findsOneWidget);
    expect(find.byKey(const Key('mode-practice')), findsOneWidget);
  });

  testWidgets('first run opens how to play, once', (tester) async {
    stillMotion(tester);
    final store = await freshStore();
    await tester.pumpWidget(EmberApp(store: store));
    await tester.pumpAndSettle();

    // The rules opened over the home screen.
    expect(find.byType(HowToScreen), findsOneWidget);
    expect(find.text('Touch a square of ash.'), findsOneWidget);
    expect(store.seenHowTo, isTrue);

    // "Got it" sits at the end of the rules, so scroll to it first. The
    // player is meant to read past the board before confirming.
    await tester.scrollUntilVisible(
      find.byKey(const Key('how-to-done')),
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('how-to-done')));
    await tester.pumpAndSettle();

    expect(find.byType(HowToScreen), findsNothing);
    expect(find.byKey(const Key('mode-daily')), findsOneWidget);
  });

  testWidgets('a touch spends one of the touches left', (tester) async {
    stillMotion(tester);
    final store = await freshStore({'seenHowTo': true});
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: EmberApp.delegates,
        supportedLocales: const [Locale('en')],
        home: PlayScreen(mode: GameMode.endless, store: store),
      ),
    );
    await tester.pumpAndSettle();

    final before = counterNamed(tester, 'Touches left');
    await tester.tap(find.byKey(const Key('cell-0')));
    await tester.pump();
    expect(counterNamed(tester, 'Touches left'), before - 1);
  });

  testWidgets('practice mode has no touch limit and records nothing',
      (tester) async {
    stillMotion(tester);
    final store = await freshStore({'seenHowTo': true});
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: EmberApp.delegates,
        supportedLocales: const [Locale('en')],
        home: PlayScreen(
          mode: GameMode.practice,
          store: store,
          practice: PracticeLevel.easy,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // No "touches left" counter at all; only embers left.
    expect(find.text('Touches left'), findsNothing);
    expect(find.text('Embers left'), findsOneWidget);

    // Touch the whole board. It must stay playable throughout.
    for (var i = 0; i < 25; i++) {
      await tester.tap(find.byKey(Key('cell-$i')));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(store.bestLevel, 0, reason: 'practice must not set a record');
    expect(store.daysPlayed, 0, reason: 'practice must not fill the map');
  });

  testWidgets('winning the daily puzzle fills the day and offers a copy',
      (tester) async {
    stillMotion(tester);
    final store = await freshStore({'seenHowTo': true});
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: EmberApp.delegates,
        supportedLocales: const [Locale('en')],
        home: PlayScreen(mode: GameMode.daily, store: store),
      ),
    );
    await tester.pumpAndSettle();

    // Play the answer straight away: every touch lands on an ember.
    final today = DateTime.now();
    final puzzle = dailyPuzzle(today.year, today.month, today.day);
    for (final spot in puzzle.spots) {
      await tester.tap(find.byKey(Key('cell-$spot')));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pumpAndSettle();

    expect(find.text('Every ember found'), findsOneWidget);
    expect(find.byKey(const Key('copy')), findsOneWidget);

    final saved = store.daily(dailyNumber(today.year, today.month, today.day));
    expect(saved, isNotNull);
    expect(saved!.won, isTrue);
    expect(saved.movesUsed, puzzle.spots.length);
  });

  testWidgets('the level banner appears before level 4 and can be dismissed',
      (tester) async {
    stillMotion(tester);
    final store = await freshStore({'seenHowTo': true});
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: EmberApp.delegates,
        supportedLocales: const [Locale('en')],
        home: PlayScreen(
          mode: GameMode.endless,
          store: store,
          runSeed: 12345,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Win levels 1 to 3 by touching the embers, then level 4 must announce
    // itself (docs/PUZZLE_MATH.md section 4). The run seed is fixed, so the
    // same puzzles can be worked out here.
    for (var level = 1; level <= 3; level++) {
      final puzzle = levelPuzzle(level, run: 12345);
      for (final spot in puzzle.spots) {
        await tester.tap(find.byKey(Key('cell-$spot')));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('next')));
      await tester.pumpAndSettle();
    }

    expect(find.byKey(const Key('banner')), findsOneWidget);
    expect(find.text('The field grows wider'), findsOneWidget);

    await tester.tap(find.byKey(const Key('banner')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('banner')), findsNothing);
    expect(find.byKey(const Key('cell-0')), findsOneWidget);
    // Level 4 is the first 6×6 field.
    expect(Board(6).cells, 36);
  });

  testWidgets('reduce motion stops the coals breathing', (tester) async {
    final store = await freshStore({'seenHowTo': true});

    Widget app() => MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: EmberApp.delegates,
          supportedLocales: const [Locale('en')],
          home: PlayScreen(
            mode: GameMode.endless,
            store: store,
            runSeed: 777,
          ),
        );

    // Motion on: something is always animating, so the tree never settles.
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.binding.hasScheduledFrame,
      isTrue,
      reason: 'the coals should be breathing',
    );

    // Motion off: one settled frame and nothing further is scheduled.
    stillMotion(tester);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(
      tester.binding.hasScheduledFrame,
      isFalse,
      reason: 'reduce motion should leave the picture still',
    );
    // Still a playable board.
    expect(find.byKey(const Key('cell-0')), findsOneWidget);
  });
}
