import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser.dart';

class Settings {
  static const int defaultLoadBatchSize = 15;
  static const int defaultPlaylistsPageItemsPerRow = 3;
  static const CollectionListItemType defaultCollectionListItemType = CollectionListItemType.vertical;
  static const ThemeMode defaultThemeMode = ThemeMode.system;

  final int loadBatchSize;
  final int playlistsPageItemsPerRow;
  final CollectionListItemType collectionListItemType;
  final ThemeMode themeMode;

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
    ThemeMode? themeMode,
  }) {
    return Settings(
      loadBatchSize: loadBatchSize ?? this.loadBatchSize,
      playlistsPageItemsPerRow: playlistsPageItemsPerRow ?? this.playlistsPageItemsPerRow,
      collectionListItemType: collectionListItemType ?? this.collectionListItemType,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}