import 'package:music_player/features/settings/domain/settings.dart';

abstract class SettingsRepository {
  Future<Settings> getSettings();
  Future<void> setSettings(Settings settings);
}