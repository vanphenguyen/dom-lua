import 'package:flutter/services.dart';

import 'store.dart';

/// Sound and vibration.
///
/// Like Rót Đầy, this uses the system's own click and the platform haptics, so
/// the app ships no audio files at all. A real crackle for the embers would
/// mean adding an audio package and assets; that is noted as not done in
/// CLAUDE.md rather than half-built here.
///
/// Every call checks the player's settings first and returns quietly when the
/// platform has nothing to offer, so the game never fails because of feedback.
abstract final class Cue {
  /// A touch that showed a number.
  static Future<void> touch(Store store) async {
    if (store.haptics) await HapticFeedback.selectionClick();
  }

  /// A touch that landed on an ember.
  static Future<void> found(Store store) async {
    if (store.haptics) await HapticFeedback.mediumImpact();
    if (store.sound) await SystemSound.play(SystemSoundType.click);
  }

  /// Every ember found.
  static Future<void> won(Store store) async {
    if (store.haptics) await HapticFeedback.heavyImpact();
    if (store.sound) await SystemSound.play(SystemSoundType.click);
  }

  /// The touches ran out.
  static Future<void> lost(Store store) async {
    if (store.haptics) await HapticFeedback.vibrate();
  }

  /// Moving around the app.
  static Future<void> tap(Store store) async {
    if (store.haptics) await HapticFeedback.selectionClick();
  }
}
