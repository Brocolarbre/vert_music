import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vert_music/features/favorites/domain/favorite_repository.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';

class FavoritesController extends ChangeNotifier {
  final FavoriteRepository _favoriteRepository;
  final LibraryRepository _libraryRepository;

  StreamSubscription<LibraryChanges>? _librarySubscription;

  Set<String> _favorites = {};
  bool _isInitialized = false;
  bool _isLoading = false;
  Object? _error;
  Future<void>? _initializationFuture;

  FavoritesController(this._favoriteRepository, this._libraryRepository) {
    _librarySubscription = _libraryRepository.changes.listen(_onLibraryChanged);
  }

  Set<String> get favorites => Set.unmodifiable(_favorites);

  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  @override
  void dispose() {
    _librarySubscription?.cancel();
    super.dispose();
  }

  Future<void> initialize() {
    if (_isInitialized) return Future.value();

    return _initializationFuture ??= _initialize();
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

  void _onLibraryChanged(LibraryChanges changes) {
    if (changes.moved.isEmpty && changes.removed.isEmpty && changes.added.isEmpty) return;

    unawaited(_reload());
  }

  Future<void> _reload() async {
    if (!_isInitialized) return;

    try {
      _favorites = Set<String>.from(await _favoriteRepository.getFavorites());
      notifyListeners();
    } catch (error, stackTrace) {
      debugPrint('Failed to reload favorites: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}