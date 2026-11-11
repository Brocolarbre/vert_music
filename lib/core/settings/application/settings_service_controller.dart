import 'package:flutter/material.dart';
import 'package:music_player/core/settings/domain/settings.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';

class SettingsServiceController extends ChangeNotifier {
  final SettingsService _settingsService;

  Settings _settings = Settings.defaultValues();

  Settings get settings => _settings;

  SettingsServiceController(this._settingsService);

  Future<void> loadSettings() async {
    _settings = await _settingsService.getSettings();
    notifyListeners();
  }

  Future<void> setLoadBatchSize(int value) async {
    _settings = _settings.copyWith(loadBatchSize: value);
    await _save();
  }

  Future<void> setPlaylistsPageItemsPerRow(int value) async {
    _settings = _settings.copyWith(playlistsPageItemsPerRow: value);
    await _save();
  }

  Future<void> setCollectionListItemType(CollectionListItemType value) async {
    _settings = _settings.copyWith(collectionListItemType: value);
    await _save();
  }

  Future<void> setThemeMode(ThemeMode value) async {
    _settings = _settings.copyWith(themeMode: value);
    await _save();
  }

  Future<void> _save() async {
    await _settingsService.setSettings(_settings);
    notifyListeners();
  }
}