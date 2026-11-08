import 'package:music_player/core/settings/domain/settings.dart';

abstract class SettingsService {
  Future<Settings> getSettings();
  Future<void> setSettings(Settings settings);
}