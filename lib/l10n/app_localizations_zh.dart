// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get languageSettingsTitle => '语言设置';

  @override
  String get selectYourLanguage => '选择语言';

  @override
  String get caffeineIntake => '咖啡因摄入量';

  @override
  String get sleepDuration => '睡眠时长';

  @override
  String get addRecord => '新增记录';

  @override
  String get todayCaffeineIntake => '今日咖啡因摄入量';

  @override
  String get todaySleepHours => '今日睡眠时长';

  @override
  String get hours => '小时';

  @override
  String get wakeTime => '清醒时段';

  @override
  String get sleepTime => '睡眠时段';

  @override
  String get caffeineLog => '咖啡因记录';

  @override
  String get inputHistory => '输入历史';

  @override
  String get calculateRecommendation => '计算';

  @override
  String get recommendationHistory => '历史记录';

  @override
  String get targetWakeTime => '清醒时段';

  @override
  String get actualSleepTime => '睡眠时段';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get languageSettingsTitle => '語言設定';

  @override
  String get selectYourLanguage => '選擇語言';

  @override
  String get caffeineIntake => '咖啡因攝取量';

  @override
  String get sleepDuration => '睡眠時數';

  @override
  String get addRecord => '新增紀錄';

  @override
  String get todayCaffeineIntake => '今日咖啡因攝取量';

  @override
  String get todaySleepHours => '今日睡眠時數';

  @override
  String get hours => '小時';

  @override
  String get wakeTime => '清醒時段';

  @override
  String get sleepTime => '睡眠時段';

  @override
  String get caffeineLog => '咖啡因紀錄';

  @override
  String get inputHistory => '輸入歷史';

  @override
  String get calculateRecommendation => '計算';

  @override
  String get recommendationHistory => '歷史紀錄';

  @override
  String get targetWakeTime => '清醒時段';

  @override
  String get actualSleepTime => '睡眠時段';
}
