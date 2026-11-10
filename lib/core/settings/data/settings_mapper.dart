import 'package:music_player/core/settings/domain/settings.dart';

class SettingsMapper {
  static Map<String, dynamic> toJson(Settings settings) => {
    'load_batch_size': settings.loadBatchSize,
    'playlists_items_per_row': settings.playlistsPageItemsPerRow,
    'collection_list_item_type': settings.collectionListItemType,
  };

  static Settings fromJson(Map<String, dynamic> json) => Settings(
    loadBatchSize: json['load_batch_size'] as int,
    playlistsPageItemsPerRow: json['playlists_page_items_per_row'] as int,
    collectionListItemType: json['collection_list_item_type'] as String,
  );
}