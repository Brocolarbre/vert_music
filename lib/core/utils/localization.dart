import 'package:music_player/features/settings/domain/language.dart';
import 'package:music_player/localization/localization.g.dart';

abstract final class Localization {
  static Future<void> setLanguage(Language language) async {
    switch (language) {
      case Language.system:
        await LocaleSettings.useDeviceLocale();
        break;
      case Language.english:
        await LocaleSettings.setLocale(AppLocale.en);
        break;
      case Language.french:
        await LocaleSettings.setLocale(AppLocale.fr);
        break;
    }
  }
}