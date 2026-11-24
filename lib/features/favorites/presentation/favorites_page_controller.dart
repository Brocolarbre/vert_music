import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/favorites/presentation/favorites_controller.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/features/browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/localization/localization.g.dart';

class FavoritesPageController extends ChangeNotifier {
  final FavoritesController favoritesController;
  late final PagedTrackListController pagedTrackListController;

  bool _isInitializing = true;
  Object? _error;

  Set<String> _knownFavorites = {};

  Future<void>? _initializationFuture;

  FavoritesPageController({
    required this.favoritesController,
    required SettingsController settingsController,
    required LoaderService loaderService,
  }) {
    pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      batchSize: settingsController.settings.loadBatchSize,
    );

    favoritesController.addListener(_onFavoritesChanged);
  }

  TrackBatchLoader? get loader => pagedTrackListController.loader;
  InfiniteScrollHandler get pagination => pagedTrackListController.pagination;
  Object? get error => _error ?? pagedTrackListController.error;

  @override
  void dispose() {
    favoritesController.removeListener(_onFavoritesChanged);
    pagedTrackListController.dispose();

    super.dispose();
  }

  Future<void> initialize() {
    return _initializationFuture ??= _initialize();
  }

  Future<void> refresh() async {
    _knownFavorites = favoritesController.favorites;
    await _reloadFavorites();
  }

  Future<void> _initialize() async {
    _isInitializing = true;
    _error = null;
    notifyListeners();

    try {
      await favoritesController.initialize();

      if (favoritesController.error != null) {
        throw StateError(t.favoritesLoadError(error: favoritesController.error.toString()));
      }

      _knownFavorites = favoritesController.favorites;
      await pagedTrackListController.load(_knownFavorites);
    } catch (error) {
      _error = error;
      _initializationFuture = null;
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  void _onFavoritesChanged() {
    if (!_isInitializing) return;

    final newFavorites = favoritesController.favorites;

    if (setEquals(_knownFavorites, newFavorites)) return;

    _knownFavorites = newFavorites;

    unawaited(_reloadFavorites());
  }

  Future<void> _reloadFavorites() async {
    _error = null;

    await pagedTrackListController.load(favoritesController.favorites);
    notifyListeners();
  }
}