import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';

class Settings {
  static const int defaultLoadBatchSize = 15;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const CollectionListItemType defaultCollectionListItemType = CollectionListItemType.vertical;

  final int loadBatchSize;
  final int playlistsPageItemsPerRow;
  final CollectionListItemType collectionListItemType;

  Settings({
    required this.loadBatchSize,
    required this.playlistsPageItemsPerRow,
    required this.collectionListItemType,
  });

  Settings.defaultValues()
    : this(
      loadBatchSize: defaultLoadBatchSize,
      playlistsPageItemsPerRow: defaultPlaylistsPageItemsPerRow,
      collectionListItemType: defaultCollectionListItemType,
    );
  
  Settings copyWith({
    int? loadBatchSize,
    int? playlistsPageItemsPerRow,
    CollectionListItemType? collectionListItemType,
  }) {
    return Settings(
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
    );
  }
}