import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';

class TrackBatchLoader extends ChangeNotifier {
  final int batchSize;
  final List<String> tracksToLoad;
  final TrackLoader trackLoader;

  final List<Track> _tracks = [];

  bool _isLoading = false;
  bool _disposed = false;
  Object? _error;

  List<Track> get tracks => List.unmodifiable(_tracks);

  bool get hasMore => _tracks.length < tracksToLoad.length;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  TrackBatchLoader({
    required List<String> tracksToLoad,
    required this.batchSize,
    required this.trackLoader,
  }) : tracksToLoad = List.unmodifiable(tracksToLoad) {
    if (batchSize <= 0) {
      throw ArgumentError.value(batchSize, 'batchSize', 'Must be greater than zero');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> loadNextBatch() async {
    if (_disposed || _isLoading || !hasMore) {
      return;
    }

    _isLoading = true;
    _error = null;
    
    notifyListeners();

    try {
      await _loadNextBatch();
    } catch (error) {
      if (!_disposed) {
        _error = error;
      }
    } finally {
      if (!_disposed) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _loadNextBatch() async {
    final start = _tracks.length;

    final paths = tracksToLoad.skip(start).take(batchSize).toList();
    if (paths.isEmpty) {
      return;
    }

    final batch = await trackLoader.loadTracks(paths);
    _tracks.addAll(batch);
  }
}