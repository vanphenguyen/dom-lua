// ignore_for_file: invalid_use_of_visible_for_testing_member
// Draws every screen to a PNG with the real fonts, so the look can be checked
// without a phone, and so the App Store pictures have raw material.
//
// Not part of the normal test run. Run it with:
//
//   flutter test tool/screenshots_test.dart --update-goldens
//   flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
//
// The pictures land in tool/screenshots/raw/. Then run
// `python tool/make_store_shots.py` to put them in a phone frame.
//
// Everything here is fixed: the date, the run seed, the ash grain, the
// animation. Two runs produce identical files, so a changed picture always
// means changed code.
import 'dart:io';

import 'package:emberfield/app.dart';
import 'package:emberfield/game/calendar.dart';
import 'package:emberfield/l10n/app_localizations.dart';
import 'package:emberfield/theme.dart';
import 'package:emberfield/game/medal.dart';
import 'package:emberfield/game/mode.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/screens/daily_done_screen.dart';
import 'package:emberfield/screens/home_screen.dart';
import 'package:emberfield/screens/how_to_screen.dart';
import 'package:emberfield/screens/map_screen.dart';
import 'package:emberfield/screens/medals_screen.dart';
import 'package:emberfield/screens/play_screen.dart';
import 'package:emberfield/screens/practice_screen.dart';
import 'package:emberfield/screens/settings_screen.dart';
import 'package:emberfield/services/store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The day the pictures are taken on. A Friday, so the daily field is the
/// 6×6 four-ember one, which is the most interesting to look at.
final _today = DateTime.utc(2026, 11, 27);

/// 'phone' (default) or 'ipad'. Set with --dart-define=DEVICE=ipad.
const _device = String.fromEnvironment('DEVICE', defaultValue: 'phone');

/// Fixed, so the endless-mode pictures always show the same field.
const _runSeed = 20261127;

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.view(File(f).readAsBytesSync().buffer)),
    );
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _loadFont('Nunito', [
      for (final w in [400, 600, 700, 800]) 'assets/fonts/Nunito-$w.ttf',
    ]);
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      await _loadFont('MaterialIcons', [
        '$flutterRoot/bin/cache/artifacts/material_fonts/'
            'materialicons-regular.otf',
      ]);
    }
  });

  setUp(() => Day.clock = () => _today);
  tearDown(() => Day.clock = null);

  /// A player a few weeks in: a streak, a record, some medals.
  Future<Store> seededStore() async {
    final today = Day.today().number;
    SharedPreferences.setMockInitialValues({
      'seenHowTo': true,
      'bestLevel': 14,
      'beatMachine': 3,
      'fiveEmberWin': true,
      'bareHanded': true,
      'medals': [
        Medal.firstEmber.name,
        Medal.bareHanded.name,
        Medal.beatMachine.name,
        Medal.beatMachineThrice.name,
        Medal.weekStreak.name,
        Medal.levelTen.name,
      ],
      // The month so far: mostly won, two of them better than the machine,
      // one lost. Enough for the map to look lived-in but not perfect.
      for (var d = 0; d < 26; d++)
        'day.${today - d}': switch (d) {
          3 => -12,
          11 => -15,
          1 || 7 || 18 => 4,
          _ => 8 + d % 4,
        },
    });
    return Store.load();
  }

  /// Sets up the view, draws [child], and saves the picture.
  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required String lang,
    required Widget Function(Store store) build,
    Future<void> Function(WidgetTester tester)? then,
  }) async {
    final ipad = _device == 'ipad';
    if (ipad) {
      // 13-inch iPad Pro: 1032 × 1376 points at 2x, the 2064 × 2752 that App
      // Store Connect asks for.
      tester.view.physicalSize = const Size(2064, 2752);
      tester.view.devicePixelRatio = 2;
      tester.view.padding = const FakeViewPadding(top: 24 * 2, bottom: 20 * 2);
      tester.view.viewPadding =
          const FakeViewPadding(top: 24 * 2, bottom: 20 * 2);
    } else {
      // iPhone 16 Pro Max: 430 × 932 points at 3x, the 1290 × 2796 that App
      // Store Connect asks for.
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
      tester.view.viewPadding =
          const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    }
    // Reduce motion: EmberTicker then paints one settled frame, with the
    // embers bloomed and the coals mid-breath. Exactly the still picture
    // wanted here, and identical on every run.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.view.reset);

    final store = await seededStore();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: emberTheme(),
        locale: Locale(lang),
        localizationsDelegates: EmberApp.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: build(store),
      ),
    );
    await tester.pumpAndSettle();
    if (then != null) await then(tester);
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        ipad
            ? 'screenshots/raw/ipad-$lang-$name.png'
            : 'screenshots/raw/$lang-$name.png',
      ),
    );
  }

  /// Touches cells until the round is part-played: a few numbers on the board
  /// and one ember found, which is what the game normally looks like.
  Future<void> partPlay(WidgetTester tester, List<int> cells) async {
    for (final c in cells) {
      await tester.tap(find.byKey(Key('cell-$c')));
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  for (final lang in ['vi', 'en']) {
    testWidgets('home ($lang)', (tester) async {
      // HomeScreen, not EmberApp: EmberApp builds its own MaterialApp, and
      // nesting one inside another would ignore the locale set here.
      await shoot(
        tester,
        'home',
        lang: lang,
        build: (s) => HomeScreen(store: s, onLanguage: (_) {}),
      );
    });

    testWidgets('daily, part played ($lang)', (tester) async {
      // The Friday field: 6×6, four embers. Touch the middle, two corners and
      // one ember, so the picture shows hot and cold numbers together.
      final puzzle = dailyPuzzle(2026, 11, 27);
      await shoot(
        tester,
        'daily',
        lang: lang,
        build: (s) => PlayScreen(mode: GameMode.daily, store: s),
        then: (t) => partPlay(t, [14, 0, 35, 21, puzzle.spots.first]),
      );
    });

    testWidgets('daily, won ($lang)', (tester) async {
      final puzzle = dailyPuzzle(2026, 11, 27);
      await shoot(
        tester,
        'daily-won',
        lang: lang,
        build: (s) => PlayScreen(mode: GameMode.daily, store: s),
        // Straight to the answer, so the result panel is on show.
        then: (t) => partPlay(t, puzzle.spots),
      );
    });

    testWidgets('daily, already played ($lang)', (tester) async {
      // What the daily card opens once the day is done. seededStore() has a
      // result for today, so there is one to show.
      await shoot(
        tester,
        'daily-done',
        lang: lang,
        build: (s) => DailyDoneScreen(store: s, day: Day.today()),
      );
    });

    testWidgets('endless ($lang)', (tester) async {
      await shoot(
        tester,
        'endless',
        lang: lang,
        build: (s) => PlayScreen(
          mode: GameMode.endless,
          store: s,
          runSeed: _runSeed,
        ),
        then: (t) => partPlay(t, [12, 0, 20]),
      );
    });

    testWidgets('map ($lang)', (tester) async {
      await shoot(
        tester,
        'map',
        lang: lang,
        build: (s) => MapScreen(store: s),
      );
    });

    testWidgets('medals ($lang)', (tester) async {
      await shoot(
        tester,
        'medals',
        lang: lang,
        build: (s) => MedalsScreen(store: s),
      );
    });

    testWidgets('how to play ($lang)', (tester) async {
      await shoot(
        tester,
        'how-to',
        lang: lang,
        build: (s) => HowToScreen(store: s),
        then: (t) => partPlay(t, [12, 6]),
      );
    });

    testWidgets('practice ($lang)', (tester) async {
      await shoot(
        tester,
        'practice',
        lang: lang,
        build: (s) => PracticeScreen(store: s),
      );
    });

    testWidgets('settings ($lang)', (tester) async {
      await shoot(
        tester,
        'settings',
        lang: lang,
        build: (s) => SettingsScreen(store: s, onLanguage: (_) {}),
      );
    });
  }
}
