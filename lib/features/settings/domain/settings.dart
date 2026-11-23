import 'package:music_player/features/settings/domain/collection_list_item_type.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';

class Settings {
  static const int defaultLoadBatchSize = 16;
  static const int defaultMaximimArtworkSize = 512;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const CollectionListItemType defaultCollectionListItemType = CollectionListItemType.vertical;
  static const ApplicationThemeMode defaultThemeMode = ApplicationThemeMode.system;

  final int loadBatchSize;
  final int maximimArtworkSize;
  final int playlistsPageItemsPerRow;
  final CollectionListItemType collectionListItemType;
  final ApplicationThemeMode themeMode;

  Settings({
    required this.loadBatchSize,
    required this.maximimArtworkSize,
    required this.playlistsPageItemsPerRow,
    required this.collectionListItemType,
    required this.themeMode,
  });

  Settings.defaultValues()
    : this(
      loadBatchSize: defaultLoadBatchSize,
      maximimArtworkSize: defaultMaximimArtworkSize,
      playlistsPageItemsPerRow: defaultPlaylistsPageItemsPerRow,
      collectionListItemType: defaultCollectionListItemType,
      themeMode: defaultThemeMode,
    );
  
  Settings copyWith({
    int? loadBatchSize,
    int? maximimArtworkSize,
    int? playlistsPageItemsPerRow,
    CollectionListItemType? collectionListItemType,
    ApplicationThemeMode? themeMode,
  }) {
    return Settings(
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      maximimArtworkSize: maximimArtworkSize ?? this.maximimArtworkSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}