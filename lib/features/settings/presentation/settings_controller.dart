import 'package:flutter/material.dart';
import 'package:music_player/core/utils/localization.dart';
import 'package:music_player/features/settings/domain/collection_list_item_type.dart';
import 'package:music_player/features/settings/domain/language.dart';
import 'package:music_player/features/settings/domain/settings.dart';
import 'package:music_player/features/settings/domain/settings_repository.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';

class SettingsController extends ChangeNotifier {
  final SettingsRepository _settingsRepository;

  Settings _settings = Settings.defaultValues();

  Settings get settings => _settings;

  SettingsController(this._settingsRepository);

  Future<void> loadSettings() async {
    _settings = await _settingsRepository.getSettings();
    await Localization.setLanguage(_settings.language);

    notifyListeners();
  }

  Future<void> setThemeMode(ApplicationThemeMode value) async {
    _settings = _settings.copyWith(themeMode: value);
    await _save();
  }

  Future<void> setLanguage(Language value) async {
    if (value == _settings.language) return;

    _settings = _settings.copyWith(language: value);
    await Localization.setLanguage(value);

    await _save();
  }

  Future<void> setLoadBatchSize(int value) async {
    if (value == _settings.loadBatchSize) return;

    _settings = _settings.copyWith(loadBatchSize: value);
    await _save();
  }

  Future<void> setMaximumArtworkSize(int value) async {
    if (value == _settings.maximimArtworkSize) return;

    _settings = _settings.copyWith(maximimArtworkSize: value);
    await _save();
  }

  Future<void> setPlaylistsPageItemsPerRow(int value) async {
    if (value == _settings.playlistsPageItemsPerRow) return;

    _settings = _settings.copyWith(playlistsPageItemsPerRow: value);
    await _save();
  }

  Future<void> setCollectionListItemType(CollectionListItemType value) async {
    if (value == _settings.collectionListItemType) return;

    _settings = _settings.copyWith(collectionListItemType: value);
    await _save();
  }

  Future<void> _save() async {
    await _settingsRepository.setSettings(_settings);
    notifyListeners();
  }
}