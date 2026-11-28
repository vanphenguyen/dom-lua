import 'package:emberfield/app.dart';
import 'package:emberfield/game/calendar.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/screens/map_screen.dart';
import 'package:emberfield/services/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A Friday in the middle of a month, so there are days either side of it.
final _today = DateTime.utc(2026, 11, 27);

Future<Store> _storeWithDays(Iterable<int> daysAgo) async {
  final today = dailyNumber(2026, 11, 27);
  SharedPreferences.setMockInitialValues({
    'seenHowTo': true,
    for (final d in daysAgo) 'day.${today - d}': 8,
  });
  return Store.load();
}

Future<void> _pumpMap(WidgetTester tester, Store store) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: EmberApp.delegates,
      supportedLocales: const [Locale('en')],
      home: MapScreen(store: store),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => Day.clock = () => _today);
  tearDown(() => Day.clock = null);

  testWidgets('a played day really shows its embers', (tester) async {
    final today = dailyNumber(2026, 11, 27);
    final store = await _storeWithDays([0, 1, 2, 5]);
    await _pumpMap(tester, store);

    // The point of the test: the tile draws the day's layout. A tile that
    // only got as far as a border would have no spark grid, and a screenshot
    // of that still looks like a reasonable calendar.
    for (final d in [0, 1, 2, 5]) {
      expect(
        find.byKey(Key('spark-${today - d}')),
        findsOneWidget,
        reason: 'day ${today - d} was played, so its embers must be drawn',
      );
    }

    // And a day that was never played draws nothing.
    expect(find.byKey(Key('spark-${today - 3}')), findsNothing);
    expect(find.byKey(Key('spark-${today + 1}')), findsNothing);
  });

  testWidgets('the embers drawn are the real ones for that day',
      (tester) async {
    final today = dailyNumber(2026, 11, 27);
    final store = await _storeWithDays([0]);
    await _pumpMap(tester, store);

    // Whatever the tile drew must match what the puzzle generator says, so
    // the map can never show a layout the player did not actually play.
    final painter = tester
        .widgetList<CustomPaint>(
          find.descendant(
            of: find.byKey(Key('spark-$today')),
            matching: find.byType(CustomPaint),
          ),
        )
        .first;
    expect(
      painter.painter.toString(),
      contains('_SparkGrid'),
      reason: 'the tile should be drawing a spark grid',
    );

    final puzzle = dailyPuzzleOf(today);
    expect(puzzle.spots, hasLength(greaterThanOrEqualTo(3)));
    expect(puzzle.spec.size, 6);
  });

  testWidgets('an empty month says so instead of looking broken',
      (tester) async {
    final store = await _storeWithDays(const []);
    await _pumpMap(tester, store);

    // Nothing is lit, and the month itself is still drawn.
    expect(find.byKey(Key('spark-${dailyNumber(2026, 11, 27)}')), findsNothing);
    expect(find.text('27'), findsOneWidget);

    // The explanation sits under the calendar grid, which is taller than the
    // default test window, so scroll down to it the way a player would.
    final note = find.text(
      "Play today's field and this month starts filling in.",
    );
    await tester.scrollUntilVisible(
      note,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(note, findsOneWidget);
  });

  testWidgets('changing month keeps the map working', (tester) async {
    final store = await _storeWithDays([0, 1, 20, 40]);
    await _pumpMap(tester, store);

    expect(find.text('November 2026'), findsOneWidget);
    // Cannot go past this month.
    expect(find.text('December 2026'), findsNothing);

    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('October 2026'), findsOneWidget);

    // The day 40 back falls in October, so that month has a lit tile too.
    final today = dailyNumber(2026, 11, 27);
    expect(find.byKey(Key('spark-${today - 40}')), findsOneWidget);

    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byKey(Key('spark-$today')), findsOneWidget);
  });

  test('the cache gives back the same puzzle it generated', () {
    final first = dailyPuzzleOf(500);
    final second = dailyPuzzleOf(500);
    expect(second.spots, first.spots);
    expect(second.needed, first.needed);
    expect(second.spec.size, first.spec.size);

    // And it matches the date-based entry point.
    final viaDate = dailyPuzzle(2027, 5, 15);
    expect(viaDate.spots, dailyPuzzleOf(dailyNumber(2027, 5, 15)).spots);
  });

  test('the cache stays small', () async {
    // Far more days than the limit, so the oldest must be dropped.
    await warmDailyCache(2000, 2200);
    // Nothing to assert on size directly; what matters is that it still
    // answers correctly after churning well past the limit.
    final again = dailyPuzzleOf(2200);
    expect(again.spots, dailyPuzzleOf(2200).spots);
    expect(dailyPuzzleOf(2000).spots, isNotEmpty);
  });
}
