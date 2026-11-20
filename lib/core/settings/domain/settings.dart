import 'package:music_player/core/settings/domain/collection_list_item_type.dart';
import 'package:music_player/core/settings/domain/application_theme_mode.dart';

class Settings {
  static const int defaultLoadBatchSize = 15;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const CollectionListItemType defaultCollectionListItemType = CollectionListItemType.vertical;
  static const ApplicationThemeMode defaultThemeMode = ApplicationThemeMode.system;

  final int loadBatchSize;
  final int playlistsPageItemsPerRow;
  final CollectionListItemType collectionListItemType;
  final ApplicationThemeMode themeMode;

  Settings({
    required this.loadBatchSize,
    required this.playlistsPageItemsPerRow,
    required this.collectionListItemType,
    required this.themeMode,
  });

  Settings.defaultValues()
    : this(
      loadBatchSize: defaultLoadBatchSize,
      playlistsPageItemsPerRow: defaultPlaylistsPageItemsPerRow,
      collectionListItemType: defaultCollectionListItemType,
      themeMode: defaultThemeMode,
    );
  
  Settings copyWith({
    int? loadBatchSize,
    int? playlistsPageItemsPerRow,
    CollectionListItemType? collectionListItemType,
    ApplicationThemeMode? themeMode,
  }) {
    return Settings(
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}