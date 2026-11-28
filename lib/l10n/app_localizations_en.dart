// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Emberfield';

  @override
  String get tagline => 'Find the embers under the ash.';

  @override
  String get modeDaily => 'Today\'s Field';

  @override
  String get modeDailySub => 'One field a day, the same for everyone';

  @override
  String get modeEndless => 'Ember to Ember';

  @override
  String get modeEndlessSub => 'Keep going as far as you can';

  @override
  String get modePractice => 'Practice';

  @override
  String get modePracticeSub => 'No limit on touches';

  @override
  String get navMap => 'Field map';

  @override
  String get navMedals => 'Achievements';

  @override
  String get navHowTo => 'How to play';

  @override
  String get navSettings => 'Settings';

  @override
  String levelLabel(int n) {
    return 'Level $n';
  }

  @override
  String get movesLeft => 'Touches left';

  @override
  String get embersLeft => 'Embers left';

  @override
  String boardLabel(int size) {
    return '$size×$size field';
  }

  @override
  String get fieldWider => 'The field grows wider';

  @override
  String get wonTitle => 'Every ember found';

  @override
  String get lostTitle => 'The ash went cold';

  @override
  String youVsMachine(int you, int machine) {
    return 'You $you touches, the machine $machine';
  }

  @override
  String get beatMachineNote => 'Fewer than the machine needed.';

  @override
  String get lossDeducible => 'The last ember could already be worked out.';

  @override
  String lossFewLeft(int n) {
    return '$n places were still possible. One more touch would have done it.';
  }

  @override
  String get lossNotEnough =>
      'Not enough to go on yet. Next time try the middle of the field first.';

  @override
  String get nextLevel => 'Next level';

  @override
  String get playAgain => 'Play again';

  @override
  String get tryAgain => 'Try again';

  @override
  String get backHome => 'Back';

  @override
  String get copyResult => 'Copy result';

  @override
  String get copiedResult => 'Result copied';

  @override
  String get dailyDoneTitle => 'Today\'s field is done';

  @override
  String get dailyComeBack => 'A new field tomorrow.';

  @override
  String dailyStreak(int n) {
    return '$n days in a row';
  }

  @override
  String get practiceEasy => 'Easy';

  @override
  String get practiceNormal => 'Normal';

  @override
  String get practiceHard => 'Hard';

  @override
  String get practiceVeryHard => 'Very hard';

  @override
  String practiceSpots(int n) {
    return '$n embers';
  }

  @override
  String get mapTitle => 'Field map';

  @override
  String get mapEmpty =>
      'Play today\'s field and this month starts filling in.';

  @override
  String get mapLegendBeat => 'Beat the machine';

  @override
  String get mapLegendWon => 'Found them all';

  @override
  String get mapLegendLost => 'Ran out of touches';

  @override
  String get mapLegendEmpty => 'Not played';

  @override
  String mapDaysWon(int won, int played) {
    return '$won of $played days won';
  }

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'January',
      '2': 'February',
      '3': 'March',
      '4': 'April',
      '5': 'May',
      '6': 'June',
      '7': 'July',
      '8': 'August',
      '9': 'September',
      '10': 'October',
      '11': 'November',
      '12': 'December',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthTitle(String name, int year) {
    return '$name $year';
  }

  @override
  String get weekdayShortMon => 'M';

  @override
  String get weekdayShortTue => 'T';

  @override
  String get weekdayShortWed => 'W';

  @override
  String get weekdayShortThu => 'T';

  @override
  String get weekdayShortFri => 'F';

  @override
  String get weekdayShortSat => 'S';

  @override
  String get weekdayShortSun => 'S';

  @override
  String get prevMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get medalsTitle => 'Achievements';

  @override
  String medalsEarned(int n, int total) {
    return '$n of $total';
  }

  @override
  String get statBestLevel => 'Best level';

  @override
  String get statStreak => 'Days in a row';

  @override
  String get statDaysWon => 'Days won';

  @override
  String get statBeatMachine => 'Times you beat the machine';

  @override
  String get medalFirstEmber => 'First ember';

  @override
  String get medalFirstEmberHow => 'Find your first ember';

  @override
  String get medalBareHanded => 'Bare handed';

  @override
  String get medalBareHandedHow =>
      'Win with every single touch landing on an ember';

  @override
  String get medalBeatMachine => 'Better than the machine';

  @override
  String get medalBeatMachineHow =>
      'Win using fewer touches than the machine needs';

  @override
  String get medalBeatMachineThrice => 'Better three times';

  @override
  String get medalBeatMachineThriceHow => 'Do that three times';

  @override
  String get medalWeekStreak => 'A week';

  @override
  String get medalWeekStreakHow => 'Win seven days in a row';

  @override
  String get medalMonthFilled => 'A month';

  @override
  String get medalMonthFilledHow => 'Win every day of one month';

  @override
  String get medalLevelTen => 'Level ten';

  @override
  String get medalLevelTenHow => 'Reach level 10 of Ember to Ember';

  @override
  String get medalLevelTwenty => 'Level twenty';

  @override
  String get medalLevelTwentyHow => 'Reach level 20';

  @override
  String get medalLevelThirty => 'Level thirty';

  @override
  String get medalLevelThirtyHow =>
      'Reach level 30, where the machine is the measure';

  @override
  String get medalFiveEmbers => 'Five embers';

  @override
  String get medalFiveEmbersHow => 'Win a 7×7 field with five embers';

  @override
  String get howToTitle => 'How to play';

  @override
  String get howToStep1 => 'Touch a square of ash.';

  @override
  String get howToStep2 =>
      'The number is how many steps away the nearest ember is. Sideways, up, down and diagonal all count as one step.';

  @override
  String get howToStep3 =>
      'A zero means you found one. Find them all before the touches run out.';

  @override
  String get howToTryIt => 'Try it here. Two embers, no limit.';

  @override
  String get howToNoGuess =>
      'You never have to pick blind: touching an ember is a good thing, and every touch tells you more.';

  @override
  String get howToDone => 'Got it';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Same as the phone';

  @override
  String get settingsSound => 'Sound';

  @override
  String get settingsHaptics => 'Vibration';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String v) {
    return 'Version $v';
  }

  @override
  String get settingsOffline =>
      'Plays offline. No ads, nothing to buy, and nothing is sent anywhere.';

  @override
  String get settingsDataNote =>
      'Records and medals are kept on this phone only. Deleting the app deletes them.';

  @override
  String shareHeader(String date) {
    return 'Emberfield $date';
  }

  @override
  String shareMoves(int used, int allowed) {
    return '$used/$allowed touches';
  }

  @override
  String get shareLost => 'ran out of touches';
}
