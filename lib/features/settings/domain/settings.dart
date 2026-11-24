import 'package:music_player/features/settings/domain/collection_list_item_type.dart';
import 'package:music_player/features/settings/domain/language.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';

class Settings {
  static const ApplicationThemeMode defaultThemeMode = ApplicationThemeMode.system;
  static const Language defaultLanguage = Language.system;
  static const int defaultLoadBatchSize = 16;
  static const int defaultMaximimArtworkSize = 512;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const CollectionListItemType defaultCollectionListItemType = CollectionListItemType.vertical;

  final ApplicationThemeMode themeMode;
  final Language language;
  final int loadBatchSize;
  final int maximimArtworkSize;
  final int playlistsPageItemsPerRow;
  final CollectionListItemType collectionListItemType;

  Settings({
    required this.themeMode,
    required this.language,
    required this.loadBatchSize,
    required this.maximimArtworkSize,
    required this.playlistsPageItemsPerRow,
    required this.collectionListItemType,
  });

  Settings.defaultValues()
    : this(
      themeMode: defaultThemeMode,
      language: defaultLanguage,
      loadBatchSize: defaultLoadBatchSize,
      maximimArtworkSize: defaultMaximimArtworkSize,
      playlistsPageItemsPerRow: defaultPlaylistsPageItemsPerRow,
      collectionListItemType: defaultCollectionListItemType,
    );
  
  Settings copyWith({
    ApplicationThemeMode? themeMode,
    Language? language,
    int? loadBatchSize,
    int? maximimArtworkSize,
    int? playlistsPageItemsPerRow,
    CollectionListItemType? collectionListItemType,
  }) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      maximimArtworkSize: maximimArtworkSize ?? this.maximimArtworkSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
    );
  }
}