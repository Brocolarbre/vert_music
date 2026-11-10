class Settings {
  static const int defaultLoadBatchSize = 15;
  static const int defaultPlaylistsPageItemsPerRow = 3;

  int loadBatchSize;
  int playlistsPageItemsPerRow;

  Settings({
    required this.loadBatchSize,
    required this.playlistsPageItemsPerRow,
  });

  Settings.defaultValues()
    : this(
      loadBatchSize: defaultLoadBatchSize,
      playlistsPageItemsPerRow: defaultPlaylistsPageItemsPerRow,
    );
}