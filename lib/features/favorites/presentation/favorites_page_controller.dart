import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/browser/domain/track_sorting_storage.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/favorites/presentation/favorites_controller.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:vert_music/features/browser/presentation/pagination/track_batch_loader.dart';

class FavoritesPageController extends ChangeNotifier {
  final FavoritesController favoritesController;
  late final PagedTrackListController pagedTrackListController;

  bool _isInitializing = true;
  Object? _error;

  Set<String> _knownFavorites = {};

  Future<void>? _initializationFuture;

  StreamSubscription<LibraryChanges>? _librarySubscription;

  FavoritesPageController({
    required this.favoritesController,
    required int loadBatchSize,
    required LoaderService loaderService,
    required MetadataRepository metadataRepository,
    required TrackSortingRepository trackSortingRepository,
    required LibraryRepository libraryRepository,
  }) {
    pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      metadataRepository: metadataRepository,
      batchSize: loadBatchSize,
      sorting: TrackSorting.alphabeticalAscending,
      sortingStorage: TrackSortingStorage.screen(trackSortingRepository, 'favorites'),
    );

    favoritesController.addListener(_onFavoritesChanged);
    _librarySubscription = libraryRepository.changes.listen(_onLibraryChanged);
  }

  TrackBatchLoader? get loader => pagedTrackListController.loader;
  InfiniteScrollHandler get pagination => pagedTrackListController.pagination;
  Object? get error => _error ?? pagedTrackListController.error;

  @override
  void dispose() {
    favoritesController.removeListener(_onFavoritesChanged);
    pagedTrackListController.dispose();

    _librarySubscription?.cancel();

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
        throw StateError(favoritesController.error.toString());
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
    final newFavorites = favoritesController.favorites;
    if (setEquals(_knownFavorites, newFavorites)) return;

    final removed = _knownFavorites.difference(newFavorites);
    final added = newFavorites.difference(_knownFavorites);
    _knownFavorites = newFavorites;

    if (_isInitializing) return;

    if (added.isEmpty) {
      removed.forEach(pagedTrackListController.removeTrack);
    } else {
      unawaited(_reloadFavorites());
    }
  }

  void _onLibraryChanged(LibraryChanges changes) {
    if (_isInitializing) return;

    if (!changes.modified.any(_knownFavorites.contains)) return;

    unawaited(_reloadFavorites());
  }

  Future<void> _reloadFavorites() async {
    _error = null;

    await pagedTrackListController.load(favoritesController.favorites);
    notifyListeners();
  }
}