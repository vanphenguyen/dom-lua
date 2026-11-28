// The text the "copy result" button puts on the clipboard.
//
// The store description promises it "shows where the embers were, never the
// route you took, so sending it spoils nothing". That promise is what these
// tests hold: a leak here would spoil the day for whoever reads the message,
// and the promise is in writing on the App Store page.
import 'package:emberfield/app.dart';
import 'package:emberfield/game/board.dart';
import 'package:emberfield/game/calendar.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/game/share_text.dart';
import 'package:emberfield/screens/daily_done_screen.dart';
import 'package:emberfield/services/store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _today = DateTime.utc(2026, 11, 27);

void main() {
  final puzzle = dailyPuzzle(2026, 11, 27);

  group('the shared text', () {
    final text = shareText(
      header: 'Đốm Lửa 27/11',
      movesLine: '11 lượt · máy cần 15',
      puzzle: puzzle,
    );

    test('draws the field, one line per row', () {
      final lines = text.split('\n');
      // Header, the moves line, then one line per row of the board.
      expect(lines.length, 2 + puzzle.spec.size);

      final board = Board(puzzle.spec.size);
      final spots = puzzle.spots.toSet();
      for (var r = 0; r < board.size; r++) {
        final want = [
          for (var c = 0; c < board.size; c++)
            spots.contains(r * board.size + c) ? '🔥' : '⬛',
        ].join();
        expect(lines[2 + r], want);
      }
    });

    test('has exactly as many embers as the puzzle', () {
      expect(
        '🔥'.allMatches(text).length,
        puzzle.spots.length,
        reason: 'the picture must match the field it came from',
      );
    });

    test('says nothing about which cells were touched', () {
      // The route is the one thing that would spoil the day. Numbers only
      // appear in the moves line, which the caller writes, so nothing below
      // the first two lines may carry a digit.
      final field = text.split('\n').skip(2).join('\n');
      expect(
        RegExp(r'\d').hasMatch(field),
        isFalse,
        reason: 'a distance reading in the picture would give the field away',
      );
      // Only the two squares and the line breaks, nothing else. No trim()
      // here: it would strip the very line breaks being counted.
      expect(
        field.replaceAll('🔥', '').replaceAll('⬛', ''),
        '\n' * (puzzle.spec.size - 1),
      );
    });

    test('the header and the result line are passed through unchanged', () {
      // They are already translated by the caller; this must not reword them.
      expect(text.startsWith('Đốm Lửa 27/11\n11 lượt · máy cần 15\n'), isTrue);
    });

    test('a lost day shares the field too', () {
      // Losing still shows where the embers were: that is the interesting
      // part, and it is what makes comparing with a friend work.
      final lost = shareText(
        header: 'Đốm Lửa 27/11',
        movesLine: 'Hết lượt',
        puzzle: puzzle,
      );
      expect('🔥'.allMatches(lost).length, puzzle.spots.length);
    });
  });

  group('the copy button', () {
    setUp(() => Day.clock = () => _today);
    tearDown(() => Day.clock = null);

    testWidgets('puts the day\'s field on the clipboard', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );

      // Catch what the app sends to the real clipboard.
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      final day = Day.today();
      SharedPreferences.setMockInitialValues({
        'seenHowTo': true,
        'day.${day.number}': 11, // won in 11
      });
      final store = await Store.load();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('vi'),
          localizationsDelegates: EmberApp.delegates,
          supportedLocales: const [Locale('vi')],
          home: DailyDoneScreen(store: store, day: day),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('copy')));
      await tester.pumpAndSettle();

      expect(copied, isNotNull, reason: 'nothing reached the clipboard');
      expect('🔥'.allMatches(copied!).length, puzzle.spots.length);
      expect(copied, contains('11'), reason: 'the move count is the point');
      // And again: no reading from the board in the shared picture.
      expect(
        RegExp(r'\d').hasMatch(copied!.split('\n').skip(2).join()),
        isFalse,
      );
    });
  });
}
