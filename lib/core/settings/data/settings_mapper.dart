import 'package:music_player/core/settings/domain/collection_list_item_type.dart';
import 'package:music_player/core/settings/domain/settings.dart';
import 'package:music_player/core/settings/domain/application_theme_mode.dart';

class SettingsMapper {
  static Map<String, dynamic> toJson(Settings settings) => {
    'load_batch_size': settings.loadBatchSize,
    'playlists_items_per_row': settings.playlistsPageItemsPerRow,
    'collection_list_item_type': settings.collectionListItemType.name,
    'theme_mode': settings.themeMode.name,
  };

  static Settings fromJson(Map<String, dynamic> json) => Settings(
    loadBatchSize: jsonToLoadBatchSize(json['load_batch_size'] as int?),
    playlistsPageItemsPerRow: jsonToPlaylistsPageItemsPerRow(json['playlists_items_per_row'] as int?),
    collectionListItemType: jsonToCollectionListItemType(json['collection_list_item_type'] as String?),
    themeMode: jsonToThemeMode(json['theme_mode'] as String?),
  );

  static int jsonToLoadBatchSize(int? value) {
    return value != null && value > 0 ? value : Settings.defaultLoadBatchSize;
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

  static ApplicationThemeMode jsonToThemeMode(String? value) {
    return ApplicationThemeMode.values.firstWhere(
      (element) => element.name == value,
      orElse: () => Settings.defaultThemeMode,
    );
  }
}