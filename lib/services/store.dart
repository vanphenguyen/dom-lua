import 'package:shared_preferences/shared_preferences.dart';

import '../game/calendar.dart';
import '../game/medal.dart';

/// How one daily puzzle went.
///
/// Only the outcome is kept. Where the embers were is *not* stored: it comes
/// back from the day number through [dailyPuzzle], which is the same on every
/// device. That keeps the save file tiny and impossible to disagree with the
/// puzzle itself.
class DailyResult {
  const DailyResult({required this.movesUsed, required this.won});

  final int movesUsed;
  final bool won;
}

/// Records, the map and medals, saved on this phone only. Nothing leaves it.
class Store {
  Store(this._prefs);

  static Future<Store> load() async => Store(await SharedPreferences.getInstance());

  static const _dayPrefix = 'day.';
  static const _bestLevelKey = 'bestLevel';
  static const _beatMachineKey = 'beatMachine';
  static const _fiveEmberWinKey = 'fiveEmberWin';
  static const _bareHandedKey = 'bareHanded';
  static const _medalsKey = 'medals';
  static const _soundKey = 'sound';
  static const _hapticsKey = 'haptics';
  static const _languageKey = 'language';
  static const _seenHowToKey = 'seenHowTo';

  final SharedPreferences _prefs;

  Future<void> reload() => _prefs.reload();

  // ---- the daily puzzle ----

  /// A lost day is stored as the negative of the touches used, and 0 touches
  /// cannot happen on a loss, so the sign is unambiguous.
  DailyResult? daily(int dayNumber) {
    final v = _prefs.getInt('$_dayPrefix$dayNumber');
    if (v == null) return null;
    return DailyResult(movesUsed: v.abs(), won: v > 0);
  }

  /// Keeps how a day went. The first attempt is the one that counts.
  ///
  /// A day already recorded is left alone: the whole point of one field a day
  /// is that it is played once. Without this, reopening the day and playing
  /// again would overwrite the record, which would turn a loss into a win, let
  /// a streak be repaired after the fact, and make the map disagree with what
  /// actually happened.
  Future<void> saveDaily(int dayNumber, DailyResult result) async {
    if (daily(dayNumber) != null) return;
    await _prefs.setInt(
      '$_dayPrefix$dayNumber',
      result.won ? result.movesUsed : -result.movesUsed,
    );
  }

  bool playedToday() => daily(Day.today().number) != null;

  /// Days in a row ending at [dayNumber] that were *won*.
  int streak(int dayNumber) {
    var n = 0;
    for (var d = dayNumber; d > 0 && (daily(d)?.won ?? false); d--) {
      n++;
    }
    return n;
  }

  int get daysPlayed =>
      _prefs.getKeys().where((k) => k.startsWith(_dayPrefix)).length;

  int get daysWon {
    var n = 0;
    for (final k in _prefs.getKeys()) {
      if (!k.startsWith(_dayPrefix)) continue;
      if ((_prefs.getInt(k) ?? 0) > 0) n++;
    }
    return n;
  }

  /// Whether every day of [month] that has already happened was won, and the
  /// month has at least one day in it. Used for the "a month" medal.
  bool monthComplete(Day month) {
    final today = Day.today().number;
    var counted = 0;
    for (final d in month.monthDays()) {
      final n = d.number;
      if (n < 1 || n > today) continue;
      if (!(daily(n)?.won ?? false)) return false;
      counted++;
    }
    return counted > 0;
  }

  // ---- endless mode ----

  int get bestLevel => _prefs.getInt(_bestLevelKey) ?? 0;

  /// Keeps a finished run. Returns whether the record was beaten.
  Future<bool> recordLevel(int level) async {
    if (level <= bestLevel) return false;
    await _prefs.setInt(_bestLevelKey, level);
    return true;
  }

  // ---- lifetime counts, for medals ----

  int get beatMachineCount => _prefs.getInt(_beatMachineKey) ?? 0;
  bool get wonFiveEmbers => _prefs.getBool(_fiveEmberWinKey) ?? false;
  bool get wonBareHanded => _prefs.getBool(_bareHandedKey) ?? false;

  /// Records one finished puzzle from any mode that counts.
  Future<void> addWin({
    required int movesUsed,
    required int machineNeeded,
    required int spots,
    required bool everyTouchHit,
  }) async {
    if (movesUsed < machineNeeded) {
      await _prefs.setInt(_beatMachineKey, beatMachineCount + 1);
    }
    if (spots >= 5) await _prefs.setBool(_fiveEmberWinKey, true);
    if (everyTouchHit) await _prefs.setBool(_bareHandedKey, true);
  }

  // ---- medals ----

  Set<Medal> get medals {
    final names = (_prefs.getStringList(_medalsKey) ?? const []).toSet();
    return {
      for (final m in Medal.values)
        if (names.contains(m.name)) m,
    };
  }

  /// Works out which medals are newly earned and keeps them. Returns only the
  /// ones won just now, so they can be announced once.
  Future<Set<Medal>> award({int levelReached = 0}) async {
    final had = medals;
    final won = <Medal>{};

    void check(Medal m, bool earned) {
      if (earned && !had.contains(m)) won.add(m);
    }

    final today = Day.today();
    check(Medal.firstEmber, daysPlayed > 0 || bestLevel > 0);
    check(Medal.bareHanded, wonBareHanded);
    check(Medal.beatMachine, beatMachineCount >= 1);
    check(Medal.beatMachineThrice, beatMachineCount >= 3);
    check(Medal.weekStreak, streak(today.number) >= 7);
    check(Medal.monthFilled, monthComplete(today.firstOfMonth));
    check(Medal.levelTen, levelReached >= 10 || bestLevel >= 10);
    check(Medal.levelTwenty, levelReached >= 20 || bestLevel >= 20);
    check(Medal.levelThirty, levelReached >= 30 || bestLevel >= 30);
    check(Medal.fiveEmbers, wonFiveEmbers);

    if (won.isNotEmpty) {
      await _prefs.setStringList(_medalsKey, [
        for (final m in {...had, ...won}) m.name,
      ]);
    }
    return won;
  }

  // ---- settings ----

  bool get sound => _prefs.getBool(_soundKey) ?? true;
  Future<void> setSound(bool on) => _prefs.setBool(_soundKey, on);

  bool get haptics => _prefs.getBool(_hapticsKey) ?? true;
  Future<void> setHaptics(bool on) => _prefs.setBool(_hapticsKey, on);

  /// Language picked in the app; null means "same as the phone".
  String? get language => _prefs.getString(_languageKey);
  Future<void> setLanguage(String? code) => code == null
      ? _prefs.remove(_languageKey)
      : _prefs.setString(_languageKey, code);

  bool get seenHowTo => _prefs.getBool(_seenHowToKey) ?? false;
  Future<void> setSeenHowTo() => _prefs.setBool(_seenHowToKey, true);
}
