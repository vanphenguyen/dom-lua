// Checks about the project itself rather than the game: things that are easy
// to get out of step by hand and painful to discover later.
import 'dart:convert';
import 'dart:io';

import 'package:emberfield/game/medal.dart';
import 'package:emberfield/game/puzzle_gen.dart';
import 'package:emberfield/screens/settings_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keys that carry real text, not the `@`-prefixed notes for translators.
Set<String> _messageKeys(String path) {
  final json = jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
  return json.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  test('the version in Settings matches pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(r'^version:\s*(\S+)', multiLine: true)
        .firstMatch(pubspec);
    expect(match, isNotNull, reason: 'pubspec.yaml has no version line');

    // pubspec says "1.0.0+1": the part before the + is the version players see.
    final pubspecVersion = match!.group(1)!.split('+').first;
    expect(
      appVersion,
      pubspecVersion,
      reason: 'appVersion in lib/screens/settings_screen.dart is '
          '"$appVersion" but pubspec.yaml says "$pubspecVersion". '
          'Settings would show the wrong number. See docs/APP_STORE.md, '
          '"Mỗi lần ra bản mới".',
    );
  });

  test('Vietnamese and English have exactly the same messages', () {
    final en = _messageKeys('lib/l10n/app_en.arb');
    final vi = _messageKeys('lib/l10n/app_vi.arb');

    // A key missing from Vietnamese is not a build error: gen-l10n falls back
    // to the English text, so English words appear in the Vietnamese app and
    // nothing complains.
    expect(
      en.difference(vi),
      isEmpty,
      reason: 'these messages have no Vietnamese and would show in English',
    );
    expect(
      vi.difference(en),
      isEmpty,
      reason: 'these Vietnamese messages are not in the template and are '
          'therefore never shown',
    );
    expect(en, isNotEmpty);
  });

  test('every message is actually used somewhere', () {
    final keys = _messageKeys('lib/l10n/app_en.arb');
    final source = StringBuffer();
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          !entity.path.contains('l10n')) {
        source.write(entity.readAsStringSync());
      }
    }
    final text = source.toString();

    final unused = [for (final k in keys) if (!text.contains('.$k')) k];
    expect(
      unused,
      isEmpty,
      reason: 'these messages are translated but never shown; either use '
          'them or take them out of both .arb files',
    );
  });

  group('frozen after release', () {
    // These are the values that decide which puzzle a given day produces and
    // how a save file is read. Changing one makes today's field differ
    // between two phones running different versions, or silently loses
    // somebody's achievements. See CLAUDE.md, rule 1.

    test('the medals keep their order and names', () {
      // Earned medals are saved by name, and the order is the order they are
      // listed on screen. Add new ones at the end only.
      expect(
        Medal.values.map((m) => m.name).toList(),
        const [
          'firstEmber',
          'bareHanded',
          'beatMachine',
          'beatMachineThrice',
          'weekStreak',
          'monthFilled',
          'levelTen',
          'levelTwenty',
          'levelThirty',
          'fiveEmbers',
        ],
      );
    });

    test('the machine averages are unchanged', () {
      // Every move budget comes from these four numbers.
      expect(machineAverage, {2: 5.84, 3: 8.81, 4: 11.30, 5: 14.87});
    });

    test('the daily specs are unchanged', () {
      expect(dailySpec(DateTime.monday).toString(), dailySpec(DateTime.thursday).toString());
      expect(
        [for (var d = 1; d <= 7; d++) dailySpec(d)]
            .map((s) => '${s.size}/${s.spots}/${s.moves}')
            .toList(),
        const [
          '6/3/12', // Monday
          '6/3/12', // Tuesday
          '6/3/12', // Wednesday
          '6/3/12', // Thursday
          '6/4/15', // Friday
          '6/4/15', // Saturday
          '6/3/16', // Sunday
        ],
      );
    });
  });
}
