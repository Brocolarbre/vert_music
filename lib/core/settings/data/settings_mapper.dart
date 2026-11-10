import 'package:music_player/core/settings/domain/settings.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';

class SettingsMapper {
  static Map<String, dynamic> toJson(Settings settings) => {
    'load_batch_size': settings.loadBatchSize,
    'playlists_items_per_row': settings.playlistsPageItemsPerRow,
    'collection_list_item_type': settings.collectionListItemType.name,
  };

  static Settings fromJson(Map<String, dynamic> json) => Settings(
    loadBatchSize: json['load_batch_size'] as int,
    playlistsPageItemsPerRow: json['playlists_items_per_row'] as int,
    collectionListItemType: stringToCollectionListItemType(json['collection_list_item_type'] as String),
  );

  static CollectionListItemType stringToCollectionListItemType(String collectionListItemType) {
    return CollectionListItemType.values.firstWhere(
      (value) => value.name == collectionListItemType,
      orElse: () => Settings.defaultCollectionListItemType,
    );
  }
}