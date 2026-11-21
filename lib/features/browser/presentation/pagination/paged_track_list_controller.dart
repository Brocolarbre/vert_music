import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/features/browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/loader/domain/track.dart';

class PagedTrackListController extends ChangeNotifier {
  final LoaderService loaderService;
  final int batchSize;

  TrackBatchLoader? _loader;
  late final InfiniteScrollHandler pagination;

  int _generation = 0;
  bool _disposed = false;
  Object? _error;
  
  PagedTrackListController({
    required this.loaderService,
    required this.batchSize,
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
  Object? get error => _error ?? _loader?.error;
  bool get isEmpty => trackPaths.isEmpty;

  @override
  void dispose() {
    _disposed = true;
    _generation++;

    _replaceLoader(null);
    pagination.dispose();

    super.dispose();
  }

  Future<void> load(Iterable<String> paths, {bool loadUntilScrollable = true}) async {
    if (_disposed) return;

    final generation = ++_generation;
    _error = null;

    final sortedPaths = paths.toList()..sort();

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
    await load(trackPaths);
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
}