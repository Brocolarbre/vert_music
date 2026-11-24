import 'package:music_player/features/settings/domain/collection_list_item_type.dart';
import 'package:music_player/features/settings/domain/language.dart';
import 'package:music_player/features/settings/domain/settings.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';

class SettingsMapper {
  static Map<String, dynamic> toJson(Settings settings) => {
    'theme_mode': settings.themeMode.name,
    'language': settings.language.name,
    'load_batch_size': settings.loadBatchSize,
    'maximum_artwork_size': settings.maximimArtworkSize,
    'playlists_items_per_row': settings.playlistsPageItemsPerRow,
    'collection_list_item_type': settings.collectionListItemType.name,
  };

  static Settings fromJson(Map<String, dynamic> json) => Settings(
    themeMode: jsonToThemeMode(json['theme_mode'] as String?),
    language: jsonToLanguage(json['language'] as String?),
    loadBatchSize: jsonToLoadBatchSize(json['load_batch_size'] as int?),
    maximimArtworkSize: jsonToMaximumArtworkSize(json['maximum_artwork_size'] as int?),
    playlistsPageItemsPerRow: jsonToPlaylistsPageItemsPerRow(json['playlists_items_per_row'] as int?),
    collectionListItemType: jsonToCollectionListItemType(json['collection_list_item_type'] as String?),
  );

  static ApplicationThemeMode jsonToThemeMode(String? value) {
    return ApplicationThemeMode.values.firstWhere(
      (element) => element.name == value,
      orElse: () => Settings.defaultThemeMode,
    );
  }

  static Language jsonToLanguage(String? value) {
    return Language.values.firstWhere(
      (element) => element.name == value,
      orElse: () => Settings.defaultLanguage,
    );
  }

  static int jsonToLoadBatchSize(int? value) {
    return value != null && value > 0 ? value : Settings.defaultLoadBatchSize;
  }

  static int jsonToMaximumArtworkSize(int? value) {
    return value != null && value >= 32 ? value : Settings.defaultMaximimArtworkSize;
  }

  static int jsonToPlaylistsPageItemsPerRow(int? value) {
    return value != null && value > 0 ? value : Settings.defaultPlaylistsPageItemsPerRow;
  }

  static CollectionListItemType jsonToCollectionListItemType(String? value) {
    return CollectionListItemType.values.firstWhere(
      (element) => element.name == value,
      orElse: () => Settings.defaultCollectionListItemType,
    );
  }
}