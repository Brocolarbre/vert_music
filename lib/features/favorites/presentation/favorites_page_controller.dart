import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:music_player/core/track_favorites/application/track_favorites_controller.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/track_batch_loader.dart';

class FavoritesPageController extends ChangeNotifier {
  final TrackFavoritesController favoritesController;
  final SettingsService settingsService;
  final TrackLoader trackLoader;

  TrackBatchLoader? _loader;
  late final InfiniteScrollHandler _pagination;

  bool _isInitializing = true;
  bool _isInitialized = false;
  Object? _error;

  Set<String> _knownFavorites = {};

  Future<void>? _initializationFuture;
  int _loaderGeneration = 0;

  FavoritesPageController({
    required this.favoritesController,
    required this.settingsService,
    required this.trackLoader,
  }) {
    _pagination = InfiniteScrollHandler(
      isLoading: () => _isInitializing || (_loader?.isLoading ?? false),
      hasMore: () => _loader?.hasMore ?? false,
      error: () => _error ?? _loader?.error,
      loadNextBatch: loadNextBatch,
    );

    favoritesController.addListener(_onFavoritesChanged);
  }

  TrackBatchLoader? get loader => _loader;
  InfiniteScrollHandler get pagination => _pagination;
  bool get isInitializing => _isInitializing;
  Object? get error => _error;

  @override
  void dispose() {
    favoritesController.removeListener(_onFavoritesChanged);

    _loader?.removeListener(_onLoaderChanged);
    _loader?.dispose();

    _pagination.dispose();

    super.dispose();
  }

  Future<void> initialize() {
    return _initializationFuture ??= _initialize();
  }

  Future<void> loadNextBatch() async {
    await _loader?.loadNextBatch();
  }

  Future<void> refresh() async {
    _error = null;
    _knownFavorites = favoritesController.favorites;

    final generation = ++_loaderGeneration;

    if (_knownFavorites.isEmpty) {
      _loader?.removeListener(_onLoaderChanged);
      _loader?.dispose();
      _loader = null;

      notifyListeners();
      return;
    }

    try {
      final settings = await settingsService.getSettings();

      if (generation != _loaderGeneration) return;

      await _createLoader(_knownFavorites, settings.loadBatchSize);

      notifyListeners();

      await _loader!.loadNextBatch();

      if (generation != _loaderGeneration) return;

      await _pagination.loadUntilScrollable();
    } catch (error) {
      if (generation != _loaderGeneration) return;

      _error = error;
      notifyListeners();
    }
  }

  Future<void> _initialize() async {
    _isInitializing = true;
    _error = null;
    notifyListeners();

    try {
      await favoritesController.initialize();

      if (favoritesController.error != null) {
        throw StateError('Could not initialize favorites: ${favoritesController.error}');
      }

      final settings = await settingsService.getSettings();

      _knownFavorites = favoritesController.favorites;
      _isInitialized = true;

      if (_knownFavorites.isEmpty) {
        _loader?.dispose();
        _loader = null;

        _isInitializing = false;
        notifyListeners();
        return;
      }

      await _createLoader(_knownFavorites, settings.loadBatchSize);

      _isInitializing = false;
      notifyListeners();

      await _loader!.loadNextBatch();
      await _pagination.loadUntilScrollable();
    } catch (error) {
      _error = error;
      _isInitializing = false;
      _initializationFuture = null;
      notifyListeners();
    }
  }

  void _onFavoritesChanged() {
    if (!_isInitialized) return;

    final newFavorites = favoritesController.favorites;

    if (setEquals(_knownFavorites, newFavorites)) return;

    _knownFavorites = newFavorites;

    unawaited(_reloadFavorites());
  }

  Future<void> _reloadFavorites() async {
    final generation = ++_loaderGeneration;

    if (_knownFavorites.isEmpty) {
      _loader?.removeListener(_onLoaderChanged);
      _loader?.dispose();
      _loader = null;

      _error = null;
      notifyListeners();
      return;
    }

    try {
      final settings = await settingsService.getSettings();

      if (generation != _loaderGeneration) return;

      await _createLoader(
        _knownFavorites,
        settings.loadBatchSize,
      );

      if (generation != _loaderGeneration) return;

      notifyListeners();

      await _loader!.loadNextBatch();

      if (generation != _loaderGeneration) return;

      await _pagination.loadUntilScrollable();
    } catch (error) {
      if (generation != _loaderGeneration) return;

      _error = error;
      notifyListeners();
    }
  }

  Future<void> _createLoader(Set<String> favoritePaths, int batchSize) async {
    final paths = favoritePaths.toList()..sort();

    final previousLoader = _loader;

    if (previousLoader != null) {
      previousLoader.removeListener(_onLoaderChanged);
    }

    final newLoader = TrackBatchLoader(
      tracksToLoad: paths,
      batchSize: batchSize,
      trackLoader: trackLoader,
    );

    _loader = newLoader;
    newLoader.addListener(_onLoaderChanged);

    previousLoader?.dispose();
  }

  void _onLoaderChanged() {
    notifyListeners();
  }
}