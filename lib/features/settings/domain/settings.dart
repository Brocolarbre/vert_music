import 'package:vert_music/features/settings/domain/collection_list_item_type.dart';
import 'package:vert_music/features/settings/domain/language.dart';
import 'package:vert_music/features/settings/domain/theme_mode.dart';

class Settings {
  static const ApplicationThemeMode defaultThemeMode = ApplicationThemeMode.system;
  static const Language defaultLanguage = Language.system;
  static const int defaultLoadBatchSize = 16;
  static const int defaultMaximumArtworkSize = 512;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const CollectionListItemType defaultCollectionListItemType = CollectionListItemType.vertical;

  final ApplicationThemeMode themeMode;
  final Language language;
  final int loadBatchSize;
  final int maximumArtworkSize;
  final int playlistsPageItemsPerRow;
  final CollectionListItemType collectionListItemType;

  Settings({
    required this.themeMode,
    required this.language,
    required this.loadBatchSize,
    required this.maximumArtworkSize,
    required this.playlistsPageItemsPerRow,
    required this.collectionListItemType,
  });

  Settings.defaultValues()
    : this(
      themeMode: defaultThemeMode,
      language: defaultLanguage,
      loadBatchSize: defaultLoadBatchSize,
      maximumArtworkSize: defaultMaximumArtworkSize,
      playlistsPageItemsPerRow: defaultPlaylistsPageItemsPerRow,
      collectionListItemType: defaultCollectionListItemType,
    );
  
  Settings copyWith({
    ApplicationThemeMode? themeMode,
    Language? language,
    int? loadBatchSize,
    int? maximumArtworkSize,
    int? playlistsPageItemsPerRow,
    CollectionListItemType? collectionListItemType,
  }) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      language: language ?? this.language,
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      maximumArtworkSize: maximumArtworkSize ?? this.maximumArtworkSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
    );
  }
}