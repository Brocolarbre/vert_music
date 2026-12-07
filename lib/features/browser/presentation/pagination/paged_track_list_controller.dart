import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_storage.dart';
import 'package:vert_music/features/browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:vert_music/features/browser/presentation/pagination/track_batch_loader.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';

class PagedTrackListController extends ChangeNotifier {
  final LoaderService loaderService;
  final MetadataRepository metadataRepository;
  final int batchSize;

  List<String> _sourcePaths = const [];

  TrackBatchLoader? _loader;
  late final InfiniteScrollHandler pagination;

  final TrackSortingStorage? sortingStorage;
  Future<void>? _restoringSorting;

  TrackSorting _sorting;
  int _generation = 0;
  bool _disposed = false;
  bool _isPreparing = false;
  Object? _error;
  
  PagedTrackListController({
    required this.loaderService,
    required this.metadataRepository,
    required this.batchSize,
    required this._sorting,
    this.sortingStorage,
  }) {
    pagination = InfiniteScrollHandler(
      isLoading: () => isLoading,
      hasMore: () => hasMore,
      error: () => error,
      loadNextBatch: loadNextBatch,
    );
  }

  TrackBatchLoader? get loader => _loader;
  List<Track> get tracks => _loader?.tracks ?? const [];
  List<String> get trackPaths => _loader?.tracksToLoad ?? const [];
  bool get isLoading => _loader?.isLoading ?? false;
  bool get hasMore => _loader?.hasMore ?? false;
  bool get isPreparing => _isPreparing;
  Object? get error => _error ?? _loader?.error;
  bool get isEmpty => trackPaths.isEmpty;
  TrackSorting get sorting => _sorting;

  @override
  void dispose() {
    _disposed = true;
    _generation++;

    _replaceLoader(null);
    pagination.dispose();

    super.dispose();
  }

  Future<void> setSorting(TrackSorting newSorting) async {
    if (_disposed || _sorting == newSorting) return;

    _sorting = newSorting;
    unawaited(_saveSorting(newSorting));

    await load(_sourcePaths);
  }

  Future<void> load(Iterable<String> paths, {bool loadUntilScrollable = true}) async {
    if (_disposed) return;

    final generation = ++_generation;
    _error = null;

    final sourcePaths = paths.toList();
    _sourcePaths = sourcePaths;

    _isPreparing = true;
    notifyListeners();

    final List<String> sortedPaths;

    try {
      await (_restoringSorting ??= _restoreSorting());
      sortedPaths = await _sortPaths(sourcePaths);
    } catch (error) {
      if (_disposed || generation != _generation) return;

      _isPreparing = false;
      _error = error;
      notifyListeners();
      return;
    }

    if (_disposed || generation != _generation) return;

    _isPreparing = false;

    if (sortedPaths.isEmpty) {
      _replaceLoader(null);
      notifyListeners();
      return;
    }

    final loader = TrackBatchLoader(
      tracksToLoad: sortedPaths,
      batchSize: batchSize,
      loaderService: loaderService,
    );

    _replaceLoader(loader);
    notifyListeners();

    try {
      await loader.loadNextBatch();
      if (_disposed || generation != _generation) return;

      if (loadUntilScrollable) {
        await pagination.loadUntilScrollable();
      }
    } catch (error) {
      if (_disposed || generation != _generation) return;
      _error = error;
    }

    if (!_disposed && generation == _generation) {
      notifyListeners();
    }
  }

  Future<void> loadNextBatch() async {
    if (_disposed || isLoading || !hasMore) return;

    try {
      await _loader?.loadNextBatch();
    } catch (error) {
      _error = error;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await load(_sourcePaths);
  }

  void moveTrack(int oldIndex, int newIndex) {
    final loader = _loader;

    if (_disposed || loader == null || _sorting != TrackSorting.custom) return;

    loader.moveTrack(oldIndex, newIndex);
    _sourcePaths = List.of(loader.tracksToLoad);
  }

  void removeTrack(String path) {
    final loader = _loader;
    if (_disposed || loader == null) return;

    loader.removeTrack(path);
    _sourcePaths = List.of(loader.tracksToLoad);

    unawaited(pagination.loadUntilScrollable());
  }

  Future<List<String>> _sortPaths(List<String> paths) async {
    if (_sorting == TrackSorting.custom) return [...paths];

    final metadata = await metadataRepository.getMetadataFor(paths);
    return TrackSorter.sortPaths(paths, metadata, sorting);
  }

  void _replaceLoader(TrackBatchLoader? loader) {
    _loader?.removeListener(_onLoaderChanged);
    _loader?.dispose();

    _loader = loader;
    _loader?.addListener(_onLoaderChanged);
  }

  void _onLoaderChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> _restoreSorting() async {
    final storage = sortingStorage;
    if (storage == null) return;

    try {
      final stored = await storage.read();
      if (stored != null) _sorting = stored;
    } catch (error, stackTrace) {
      debugPrint('Failed to read the saved sorting: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> _saveSorting(TrackSorting sorting) async {
    final storage = sortingStorage;
    if (storage == null) return;

    try {
      await storage.write(sorting);
    } catch (error, stackTrace) {
      debugPrint('Failed to save the sorting: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}