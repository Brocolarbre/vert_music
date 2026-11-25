import 'package:flutter/material.dart';
import 'package:vert_music/features/favorites/domain/favorite_repository.dart';

class FavoritesController extends ChangeNotifier {
  final FavoriteRepository _favoriteRepository;

  Set<String> _favorites = {};
  bool _isInitialized = false;
  bool _isLoading = false;
  Object? _error;
  Future<void>? _initializationFuture;

  FavoritesController(this._favoriteRepository);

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
      _favorites = Set<String>.from(await _favoriteRepository.getFavorites());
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
      throw StateError(_error.toString());
    }

    if (_favorites.contains(track) == favorite) return;

    await _favoriteRepository.setFavorite(track, favorite);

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