import 'package:vert_music/features/settings/domain/language.dart';
import 'package:vert_music/localization/localization.g.dart';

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
      case Language.italian:
        await LocaleSettings.setLocale(AppLocale.it);
        break;
      case Language.german:
        await LocaleSettings.setLocale(AppLocale.de);
        break;
      case Language.spanish:
        await LocaleSettings.setLocale(AppLocale.es);
        break;
    }
  }
}