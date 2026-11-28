/// The ten medals (docs/GAME_DESIGN.md, "Huy chương").
///
/// Each one names a concrete feat; none is just "played a lot".
///
/// Do not reorder or rename: the earned set is saved by name
/// (lib/services/store.dart). Add new ones at the end.
enum Medal {
  /// Found a first ember, ever.
  firstEmber,

  /// Won a puzzle where every single touch landed on an ember.
  bareHanded,

  /// Won a puzzle using fewer touches than the machine needed.
  beatMachine,

  /// Did that three times.
  beatMachineThrice,

  /// Solved seven days in a row in "Đồng tro hôm nay".
  weekStreak,

  /// Filled a whole calendar month on the map.
  monthFilled,

  /// Reached level 10 of "Đốm nối đốm".
  levelTen,

  /// Reached level 20.
  levelTwenty,

  /// Reached level 30, where the slack is gone and the machine is the measure.
  levelThirty,

  /// Won a 7×7 five-ember puzzle.
  fiveEmbers,
}
