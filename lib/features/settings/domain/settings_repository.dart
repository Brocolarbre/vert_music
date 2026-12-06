import 'package:vert_music/features/settings/domain/settings.dart';

abstract class SettingsRepository {
  Future<Settings> getSettings();
  Future<void> setSettings(Settings settings);
  Future<void> openApplicationSettings();
}