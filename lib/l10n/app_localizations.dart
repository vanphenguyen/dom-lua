import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Emberfield'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Find the embers under the ash.'**
  String get tagline;

  /// No description provided for @modeDaily.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Field'**
  String get modeDaily;

  /// No description provided for @modeDailySub.
  ///
  /// In en, this message translates to:
  /// **'One field a day, the same for everyone'**
  String get modeDailySub;

  /// No description provided for @modeEndless.
  ///
  /// In en, this message translates to:
  /// **'Ember to Ember'**
  String get modeEndless;

  /// No description provided for @modeEndlessSub.
  ///
  /// In en, this message translates to:
  /// **'Keep going as far as you can'**
  String get modeEndlessSub;

  /// No description provided for @modePractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get modePractice;

  /// No description provided for @modePracticeSub.
  ///
  /// In en, this message translates to:
  /// **'No limit on touches'**
  String get modePracticeSub;

  /// No description provided for @navMap.
  ///
  /// In en, this message translates to:
  /// **'Field map'**
  String get navMap;

  /// No description provided for @navMedals.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get navMedals;

  /// No description provided for @navHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get navHowTo;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @levelLabel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String levelLabel(int n);

  /// No description provided for @movesLeft.
  ///
  /// In en, this message translates to:
  /// **'Touches left'**
  String get movesLeft;

  /// No description provided for @embersLeft.
  ///
  /// In en, this message translates to:
  /// **'Embers left'**
  String get embersLeft;

  /// No description provided for @boardLabel.
  ///
  /// In en, this message translates to:
  /// **'{size}×{size} field'**
  String boardLabel(int size);

  /// No description provided for @fieldWider.
  ///
  /// In en, this message translates to:
  /// **'The field grows wider'**
  String get fieldWider;

  /// No description provided for @wonTitle.
  ///
  /// In en, this message translates to:
  /// **'Every ember found'**
  String get wonTitle;

  /// No description provided for @lostTitle.
  ///
  /// In en, this message translates to:
  /// **'The ash went cold'**
  String get lostTitle;

  /// No description provided for @youVsMachine.
  ///
  /// In en, this message translates to:
  /// **'You {you} touches, the machine {machine}'**
  String youVsMachine(int you, int machine);

  /// No description provided for @beatMachineNote.
  ///
  /// In en, this message translates to:
  /// **'Fewer than the machine needed.'**
  String get beatMachineNote;

  /// No description provided for @lossDeducible.
  ///
  /// In en, this message translates to:
  /// **'The last ember could already be worked out.'**
  String get lossDeducible;

  /// No description provided for @lossFewLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} places were still possible. One more touch would have done it.'**
  String lossFewLeft(int n);

  /// No description provided for @lossNotEnough.
  ///
  /// In en, this message translates to:
  /// **'Not enough to go on yet. Next time try the middle of the field first.'**
  String get lossNotEnough;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next level'**
  String get nextLevel;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backHome;

  /// No description provided for @copyResult.
  ///
  /// In en, this message translates to:
  /// **'Copy result'**
  String get copyResult;

  /// No description provided for @copiedResult.
  ///
  /// In en, this message translates to:
  /// **'Result copied'**
  String get copiedResult;

  /// No description provided for @dailyDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s field is done'**
  String get dailyDoneTitle;

  /// No description provided for @dailyComeBack.
  ///
  /// In en, this message translates to:
  /// **'A new field tomorrow.'**
  String get dailyComeBack;

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'{n} days in a row'**
  String dailyStreak(int n);

  /// No description provided for @practiceEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get practiceEasy;

  /// No description provided for @practiceNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get practiceNormal;

  /// No description provided for @practiceHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get practiceHard;

  /// No description provided for @practiceVeryHard.
  ///
  /// In en, this message translates to:
  /// **'Very hard'**
  String get practiceVeryHard;

  /// No description provided for @practiceSpots.
  ///
  /// In en, this message translates to:
  /// **'{n} embers'**
  String practiceSpots(int n);

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Field map'**
  String get mapTitle;

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'Play today\'s field and this month starts filling in.'**
  String get mapEmpty;

  /// No description provided for @mapLegendBeat.
  ///
  /// In en, this message translates to:
  /// **'Beat the machine'**
  String get mapLegendBeat;

  /// No description provided for @mapLegendWon.
  ///
  /// In en, this message translates to:
  /// **'Found them all'**
  String get mapLegendWon;

  /// No description provided for @mapLegendLost.
  ///
  /// In en, this message translates to:
  /// **'Ran out of touches'**
  String get mapLegendLost;

  /// No description provided for @mapLegendEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not played'**
  String get mapLegendEmpty;

  /// No description provided for @mapDaysWon.
  ///
  /// In en, this message translates to:
  /// **'{won} of {played} days won'**
  String mapDaysWon(int won, int played);

  /// No description provided for @monthName.
  ///
  /// In en, this message translates to:
  /// **'{month, select, 1{January} 2{February} 3{March} 4{April} 5{May} 6{June} 7{July} 8{August} 9{September} 10{October} 11{November} 12{December} other{}}'**
  String monthName(String month);

  /// No description provided for @monthTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} {year}'**
  String monthTitle(String name, int year);

  /// No description provided for @weekdayShortMon.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get weekdayShortMon;

  /// No description provided for @weekdayShortTue.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayShortTue;

  /// No description provided for @weekdayShortWed.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weekdayShortWed;

  /// No description provided for @weekdayShortThu.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayShortThu;

  /// No description provided for @weekdayShortFri.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get weekdayShortFri;

  /// No description provided for @weekdayShortSat.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdayShortSat;

  /// No description provided for @weekdayShortSun.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdayShortSun;

  /// No description provided for @prevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get prevMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @medalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get medalsTitle;

  /// No description provided for @medalsEarned.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String medalsEarned(int n, int total);

  /// No description provided for @statBestLevel.
  ///
  /// In en, this message translates to:
  /// **'Best level'**
  String get statBestLevel;

  /// No description provided for @statStreak.
  ///
  /// In en, this message translates to:
  /// **'Days in a row'**
  String get statStreak;

  /// No description provided for @statDaysWon.
  ///
  /// In en, this message translates to:
  /// **'Days won'**
  String get statDaysWon;

  /// No description provided for @statBeatMachine.
  ///
  /// In en, this message translates to:
  /// **'Times you beat the machine'**
  String get statBeatMachine;

  /// No description provided for @medalFirstEmber.
  ///
  /// In en, this message translates to:
  /// **'First ember'**
  String get medalFirstEmber;

  /// No description provided for @medalFirstEmberHow.
  ///
  /// In en, this message translates to:
  /// **'Find your first ember'**
  String get medalFirstEmberHow;

  /// No description provided for @medalBareHanded.
  ///
  /// In en, this message translates to:
  /// **'Bare handed'**
  String get medalBareHanded;

  /// No description provided for @medalBareHandedHow.
  ///
  /// In en, this message translates to:
  /// **'Win with every single touch landing on an ember'**
  String get medalBareHandedHow;

  /// No description provided for @medalBeatMachine.
  ///
  /// In en, this message translates to:
  /// **'Better than the machine'**
  String get medalBeatMachine;

  /// No description provided for @medalBeatMachineHow.
  ///
  /// In en, this message translates to:
  /// **'Win using fewer touches than the machine needs'**
  String get medalBeatMachineHow;

  /// No description provided for @medalBeatMachineThrice.
  ///
  /// In en, this message translates to:
  /// **'Better three times'**
  String get medalBeatMachineThrice;

  /// No description provided for @medalBeatMachineThriceHow.
  ///
  /// In en, this message translates to:
  /// **'Do that three times'**
  String get medalBeatMachineThriceHow;

  /// No description provided for @medalWeekStreak.
  ///
  /// In en, this message translates to:
  /// **'A week'**
  String get medalWeekStreak;

  /// No description provided for @medalWeekStreakHow.
  ///
  /// In en, this message translates to:
  /// **'Win seven days in a row'**
  String get medalWeekStreakHow;

  /// No description provided for @medalMonthFilled.
  ///
  /// In en, this message translates to:
  /// **'A month'**
  String get medalMonthFilled;

  /// No description provided for @medalMonthFilledHow.
  ///
  /// In en, this message translates to:
  /// **'Win every day of one month'**
  String get medalMonthFilledHow;

  /// No description provided for @medalLevelTen.
  ///
  /// In en, this message translates to:
  /// **'Level ten'**
  String get medalLevelTen;

  /// No description provided for @medalLevelTenHow.
  ///
  /// In en, this message translates to:
  /// **'Reach level 10 of Ember to Ember'**
  String get medalLevelTenHow;

  /// No description provided for @medalLevelTwenty.
  ///
  /// In en, this message translates to:
  /// **'Level twenty'**
  String get medalLevelTwenty;

  /// No description provided for @medalLevelTwentyHow.
  ///
  /// In en, this message translates to:
  /// **'Reach level 20'**
  String get medalLevelTwentyHow;

  /// No description provided for @medalLevelThirty.
  ///
  /// In en, this message translates to:
  /// **'Level thirty'**
  String get medalLevelThirty;

  /// No description provided for @medalLevelThirtyHow.
  ///
  /// In en, this message translates to:
  /// **'Reach level 30, where the machine is the measure'**
  String get medalLevelThirtyHow;

  /// No description provided for @medalFiveEmbers.
  ///
  /// In en, this message translates to:
  /// **'Five embers'**
  String get medalFiveEmbers;

  /// No description provided for @medalFiveEmbersHow.
  ///
  /// In en, this message translates to:
  /// **'Win a 7×7 field with five embers'**
  String get medalFiveEmbersHow;

  /// No description provided for @howToTitle.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get howToTitle;

  /// No description provided for @howToStep1.
  ///
  /// In en, this message translates to:
  /// **'Touch a square of ash.'**
  String get howToStep1;

  /// No description provided for @howToStep2.
  ///
  /// In en, this message translates to:
  /// **'The number is how many steps away the nearest ember is. Sideways, up, down and diagonal all count as one step.'**
  String get howToStep2;

  /// No description provided for @howToStep3.
  ///
  /// In en, this message translates to:
  /// **'A zero means you found one. Find them all before the touches run out.'**
  String get howToStep3;

  /// No description provided for @howToTryIt.
  ///
  /// In en, this message translates to:
  /// **'Try it here. Two embers, no limit.'**
  String get howToTryIt;

  /// No description provided for @howToNoGuess.
  ///
  /// In en, this message translates to:
  /// **'You never have to pick blind: touching an ember is a good thing, and every touch tells you more.'**
  String get howToNoGuess;

  /// No description provided for @howToDone.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get howToDone;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get settingsSound;

  /// No description provided for @settingsHaptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsHaptics;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String settingsVersion(String v);

  /// No description provided for @settingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Plays offline. No ads, nothing to buy, and nothing is sent anywhere.'**
  String get settingsOffline;

  /// No description provided for @settingsDataNote.
  ///
  /// In en, this message translates to:
  /// **'Records and medals are kept on this phone only. Deleting the app deletes them.'**
  String get settingsDataNote;

  /// No description provided for @shareHeader.
  ///
  /// In en, this message translates to:
  /// **'Emberfield {date}'**
  String shareHeader(String date);

  /// No description provided for @shareMoves.
  ///
  /// In en, this message translates to:
  /// **'{used}/{allowed} touches'**
  String shareMoves(int used, int allowed);

  /// No description provided for @shareLost.
  ///
  /// In en, this message translates to:
  /// **'ran out of touches'**
  String get shareLost;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
