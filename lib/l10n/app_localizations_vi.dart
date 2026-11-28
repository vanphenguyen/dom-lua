// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Đốm Lửa';

  @override
  String get tagline => 'Tìm những đốm lửa dưới lớp tro.';

  @override
  String get modeDaily => 'Đồng tro hôm nay';

  @override
  String get modeDailySub => 'Mỗi ngày một đồng tro, ai cũng giống nhau';

  @override
  String get modeEndless => 'Đốm nối đốm';

  @override
  String get modeEndlessSub => 'Đi được bao xa thì đi';

  @override
  String get modePractice => 'Tập suy';

  @override
  String get modePracticeSub => 'Không giới hạn lượt chạm';

  @override
  String get navMap => 'Bản đồ đồng tro';

  @override
  String get navMedals => 'Thành tích';

  @override
  String get navHowTo => 'Cách chơi';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String levelLabel(int n) {
    return 'Màn $n';
  }

  @override
  String get movesLeft => 'Lượt còn lại';

  @override
  String get embersLeft => 'Đốm còn lại';

  @override
  String boardLabel(int size) {
    return 'Đồng tro $size×$size';
  }

  @override
  String get fieldWider => 'Đồng tro rộng hơn';

  @override
  String get wonTitle => 'Đã tìm hết đốm';

  @override
  String get lostTitle => 'Tro đã nguội';

  @override
  String youVsMachine(int you, int machine) {
    return 'Bạn $you lượt, máy $machine lượt';
  }

  @override
  String get beatMachineNote => 'Ít hơn máy cần.';

  @override
  String get lossDeducible => 'Đốm cuối đã có thể suy ra được.';

  @override
  String lossFewLeft(int n) {
    return 'Còn $n chỗ có thể. Thêm một lượt nữa là ra.';
  }

  @override
  String get lossNotEnough =>
      'Chưa đủ tin. Lần sau thử chạm vào giữa đồng tro trước.';

  @override
  String get nextLevel => 'Màn tiếp';

  @override
  String get playAgain => 'Chơi lại';

  @override
  String get tryAgain => 'Thử lại';

  @override
  String get backHome => 'Quay lại';

  @override
  String get copyResult => 'Chép kết quả';

  @override
  String get copiedResult => 'Đã chép kết quả';

  @override
  String get dailyDoneTitle => 'Xong đồng tro hôm nay';

  @override
  String get dailyComeBack => 'Mai có đồng tro mới.';

  @override
  String dailyStreak(int n) {
    return '$n ngày liền';
  }

  @override
  String get practiceEasy => 'Dễ';

  @override
  String get practiceNormal => 'Thường';

  @override
  String get practiceHard => 'Khó';

  @override
  String get practiceVeryHard => 'Rất khó';

  @override
  String practiceSpots(int n) {
    return '$n đốm';
  }

  @override
  String get mapTitle => 'Bản đồ đồng tro';

  @override
  String get mapEmpty =>
      'Chơi đồng tro hôm nay thì tháng này bắt đầu sáng dần.';

  @override
  String get mapLegendBeat => 'Hơn máy';

  @override
  String get mapLegendWon => 'Tìm hết đốm';

  @override
  String get mapLegendLost => 'Hết lượt';

  @override
  String get mapLegendEmpty => 'Chưa chơi';

  @override
  String mapDaysWon(int won, int played) {
    return 'Thắng $won trong $played ngày';
  }

  @override
  String monthName(String month) {
    String _temp0 = intl.Intl.selectLogic(month, {
      '1': 'Tháng một',
      '2': 'Tháng hai',
      '3': 'Tháng ba',
      '4': 'Tháng tư',
      '5': 'Tháng năm',
      '6': 'Tháng sáu',
      '7': 'Tháng bảy',
      '8': 'Tháng tám',
      '9': 'Tháng chín',
      '10': 'Tháng mười',
      '11': 'Tháng mười một',
      '12': 'Tháng mười hai',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String monthTitle(String name, int year) {
    return '$name $year';
  }

  @override
  String get weekdayShortMon => 'H';

  @override
  String get weekdayShortTue => 'B';

  @override
  String get weekdayShortWed => 'T';

  @override
  String get weekdayShortThu => 'N';

  @override
  String get weekdayShortFri => 'S';

  @override
  String get weekdayShortSat => 'B';

  @override
  String get weekdayShortSun => 'C';

  @override
  String get prevMonth => 'Tháng trước';

  @override
  String get nextMonth => 'Tháng sau';

  @override
  String get medalsTitle => 'Thành tích';

  @override
  String medalsEarned(int n, int total) {
    return '$n trên $total';
  }

  @override
  String get statBestLevel => 'Màn cao nhất';

  @override
  String get statStreak => 'Ngày liền';

  @override
  String get statDaysWon => 'Số ngày thắng';

  @override
  String get statBeatMachine => 'Số lần hơn máy';

  @override
  String get medalFirstEmber => 'Đốm đầu';

  @override
  String get medalFirstEmberHow => 'Tìm được đốm lửa đầu tiên';

  @override
  String get medalBareHanded => 'Tay không';

  @override
  String get medalBareHandedHow => 'Thắng mà lượt nào cũng chạm trúng đốm';

  @override
  String get medalBeatMachine => 'Hơn máy';

  @override
  String get medalBeatMachineHow => 'Thắng bằng số lượt ít hơn máy cần';

  @override
  String get medalBeatMachineThrice => 'Hơn máy ba lần';

  @override
  String get medalBeatMachineThriceHow => 'Làm được việc trên ba lần';

  @override
  String get medalWeekStreak => 'Một tuần';

  @override
  String get medalWeekStreakHow => 'Thắng bảy ngày liền';

  @override
  String get medalMonthFilled => 'Một tháng';

  @override
  String get medalMonthFilledHow => 'Thắng mọi ngày trong một tháng';

  @override
  String get medalLevelTen => 'Màn mười';

  @override
  String get medalLevelTenHow => 'Tới màn 10 của Đốm nối đốm';

  @override
  String get medalLevelTwenty => 'Màn hai mươi';

  @override
  String get medalLevelTwentyHow => 'Tới màn 20';

  @override
  String get medalLevelThirty => 'Màn ba mươi';

  @override
  String get medalLevelThirtyHow => 'Tới màn 30, chỗ phải chơi ngang máy';

  @override
  String get medalFiveEmbers => 'Năm đốm';

  @override
  String get medalFiveEmbersHow => 'Thắng một đồng tro 7×7 có năm đốm';

  @override
  String get howToTitle => 'Cách chơi';

  @override
  String get howToStep1 => 'Chạm vào một ô tro.';

  @override
  String get howToStep2 =>
      'Con số là đốm gần nhất cách mấy bước. Đi ngang, dọc hay chéo đều tính một bước.';

  @override
  String get howToStep3 =>
      'Số 0 là tìm được một đốm. Tìm hết đốm trước khi hết lượt chạm.';

  @override
  String get howToTryIt => 'Thử ngay ở đây. Hai đốm, không giới hạn lượt.';

  @override
  String get howToNoGuess =>
      'Không bao giờ phải nhắm mắt chọn: chạm trúng đốm là việc tốt, và mọi lần chạm đều cho thêm tin.';

  @override
  String get howToDone => 'Đã hiểu';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystem => 'Giống điện thoại';

  @override
  String get settingsSound => 'Âm thanh';

  @override
  String get settingsHaptics => 'Rung';

  @override
  String get settingsAbout => 'Về game';

  @override
  String settingsVersion(String v) {
    return 'Phiên bản $v';
  }

  @override
  String get settingsOffline =>
      'Chơi không cần mạng. Không quảng cáo, không bán gì, và không gửi gì đi đâu.';

  @override
  String get settingsDataNote =>
      'Kỷ lục và huy chương chỉ nằm trong điện thoại này. Xóa app là mất.';

  @override
  String shareHeader(String date) {
    return 'Đốm Lửa $date';
  }

  @override
  String shareMoves(int used, int allowed) {
    return '$used/$allowed lượt';
  }

  @override
  String get shareLost => 'hết lượt';
}
