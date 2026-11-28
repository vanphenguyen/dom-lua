// "Đồng tro hôm nay" is played once a day. These tests hold that line.
//
// Before this was enforced, finishing the day and tapping the card again dealt
// a fresh round and overwrote the record, so a loss could be turned into a win
// and a broken streak repaired after the fact.
import 'package:emberfield/app.dart';
import 'package:emberfield/game/calendar.dart';
import 'package:emberfield/game/mode.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/screens/daily_done_screen.dart';
import 'package:emberfield/screens/play_screen.dart';
import 'package:emberfield/services/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime.utc(2026, 11, 27);
int get _todayNumber => dailyNumber(2026, 11, 27);

Future<Store> _store([Map<String, Object> seed = const {}]) async {
  SharedPreferences.setMockInitialValues({'seenHowTo': true, ...seed});
  return Store.load();
}

void _still(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

Widget _app(Store store) => EmberApp(store: store);

void main() {
  setUp(() => Day.clock = () => _today);
  tearDown(() => Day.clock = null);

  group('a day is recorded once', () {
    test('a second result for the same day is ignored', () async {
      final store = await _store();

      await store.saveDaily(
        _todayNumber,
        const DailyResult(movesUsed: 11, won: false),
      );
      expect(store.daily(_todayNumber)!.won, isFalse);
      expect(store.daily(_todayNumber)!.movesUsed, 11);

      // Playing again must not turn the loss into a win.
      await store.saveDaily(
        _todayNumber,
        const DailyResult(movesUsed: 4, won: true),
      );
      final saved = store.daily(_todayNumber)!;
      expect(saved.won, isFalse, reason: 'the first attempt is the record');
      expect(saved.movesUsed, 11);
    });

    test('a win cannot be rewritten as a better win either', () async {
      final store = await _store();
      await store.saveDaily(
        _todayNumber,
        const DailyResult(movesUsed: 10, won: true),
      );
      await store.saveDaily(
        _todayNumber,
        const DailyResult(movesUsed: 3, won: true),
      );
      expect(store.daily(_todayNumber)!.movesUsed, 10);
    });

    test('a broken streak cannot be repaired after the fact', () async {
      // Won today and two days ago, lost the day in between.
      final store = await _store({
        'day.$_todayNumber': 8,
        'day.${_todayNumber - 1}': -12,
        'day.${_todayNumber - 2}': 9,
      });
      expect(store.streak(_todayNumber), 1);

      await store.saveDaily(
        _todayNumber - 1,
        const DailyResult(movesUsed: 7, won: true),
      );
      expect(
        store.streak(_todayNumber),
        1,
        reason: 'yesterday was lost and must stay lost',
      );
    });

    test('other days are untouched', () async {
      final store = await _store({'day.$_todayNumber': 8});
      await store.saveDaily(
        _todayNumber - 1,
        const DailyResult(movesUsed: 6, won: true),
      );
      expect(store.daily(_todayNumber - 1)!.movesUsed, 6);
      expect(store.daily(_todayNumber)!.movesUsed, 8);
    });
  });

  group('the home card', () {
    testWidgets('a day not yet played opens a round', (tester) async {
      _still(tester);
      await tester.pumpWidget(_app(await _store()));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('mode-daily')));
      await tester.pumpAndSettle();

      expect(find.byType(PlayScreen), findsOneWidget);
      expect(find.byType(DailyDoneScreen), findsNothing);
    });

    testWidgets('a day already played opens its result instead',
        (tester) async {
      _still(tester);
      final store = await _store({'day.$_todayNumber': 7});
      await tester.pumpWidget(_app(store));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('mode-daily')));
      await tester.pumpAndSettle();

      expect(find.byType(DailyDoneScreen), findsOneWidget);
      expect(
        find.byType(PlayScreen),
        findsNothing,
        reason: 'the day must not be playable twice',
      );
      expect(find.byKey(const Key('daily-done')), findsOneWidget);
      // The result is on show, with the copy button next to it.
      expect(find.byKey(const Key('copy')), findsOneWidget);
    });

    testWidgets('playing today switches the card over', (tester) async {
      _still(tester);
      final store = await _store();
      await tester.pumpWidget(_app(store));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('mode-daily')));
      await tester.pumpAndSettle();

      // Straight to the answer.
      final puzzle = dailyPuzzle(2026, 11, 27);
      for (final spot in puzzle.spots) {
        await tester.tap(find.byKey(Key('cell-$spot')));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pumpAndSettle();
      expect(store.daily(_todayNumber)!.won, isTrue);

      // Back out, and the card now leads to the result.
      await tester.tap(find.byKey(const Key('next')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mode-daily')));
      await tester.pumpAndSettle();
      expect(find.byType(DailyDoneScreen), findsOneWidget);
    });
  });

  group('the other modes are not limited', () {
    testWidgets('endless can be played over and over', (tester) async {
      _still(tester);
      final store = await _store();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: EmberApp.delegates,
          supportedLocales: const [Locale('en')],
          home: PlayScreen(
            mode: GameMode.endless,
            store: store,
            runSeed: 4242,
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final spot in levelPuzzle(1, run: 4242).spots) {
        await tester.tap(find.byKey(Key('cell-$spot')));
        await tester.pump(const Duration(milliseconds: 40));
      }
      await tester.pumpAndSettle();
      expect(store.bestLevel, 1);

      // On to level 2, and the day's record is untouched by any of it.
      await tester.tap(find.byKey(const Key('next')));
      await tester.pumpAndSettle();
      expect(find.text('Level 2'), findsOneWidget);
      expect(store.daily(_todayNumber), isNull);
    });
  });
}
