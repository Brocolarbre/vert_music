import 'package:flutter/material.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';

class TrackFavoritesController extends ChangeNotifier {
  final TrackFavoritesService favoritesService;

  Set<String> _favorites = {};
  bool _isInitialized = false;
  bool _isLoading = false;
  Object? _error;
  Future<void>? _initializationFuture;

  TrackFavoritesController({
    required this.favoritesService,
  });

  Set<String> get favorites => Set.unmodifiable(_favorites);

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  Future<void> initialize() {
    if (_isInitialized) return Future.value();

    return _initializationFuture ??= _initialize();
  }

  Future<void> _initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _favorites = await favoritesService.getFavorites();
      _isInitialized = true;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    if (!_isInitialized) {
      _initializationFuture = null;
    }
  }

  Future<void> setFavorite(String track, bool favorite) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (_error != null) {
      throw StateError('Favorites could not be initialized: $_error');
    }

    if (_favorites.contains(track) == favorite) return;

    await favoritesService.setFavorite(track, favorite);

    if (favorite) {
      _favorites.add(track);
    } else {
      _favorites.remove(track);
    }

    notifyListeners();
  }

  Future<void> toggleFavorite(String track) async {
    await setFavorite(track, !isFavorite(track));
  }

  bool isFavorite(String trackPath) {
    return _favorites.contains(trackPath);
  }
}