class Settings {
  static const int defaultLoadBatchSize = 15;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const String defaultCollectionListItemType = 'vertical';

  final int loadBatchSize;
  final int playlistsPageItemsPerRow;
  final String collectionListItemType;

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
    String? collectionListItemType,
  }) {
    return Settings(
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
    );
  }
}