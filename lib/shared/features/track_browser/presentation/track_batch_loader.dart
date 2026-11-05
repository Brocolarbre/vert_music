import 'package:flutter/foundation.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';

class TrackBatchLoader extends ChangeNotifier {
  final int batchSize;
  final List<String> tracksToLoad;
  final TrackLoader trackLoader;

  final List<Track> _tracks = [];

  int _nextPathIndex = 0;
  bool _isLoading = false;
  bool _disposed = false;
  Object? _error;

  TrackBatchLoader({
    required List<String> tracksToLoad,
    required this.batchSize,
    required this.trackLoader,
  }) : tracksToLoad = List.unmodifiable(tracksToLoad) {
    if (batchSize <= 0) {
      throw ArgumentError.value(batchSize, 'batchSize', 'Must be greater than zero');
    }
  }

  List<Track> get tracks => List.unmodifiable(_tracks);
  bool get hasMore => _nextPathIndex < tracksToLoad.length;
  bool get isLoading => _isLoading;
  Object? get error => _error;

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
      final start = _nextPathIndex;
      final end = start + batchSize < tracksToLoad.length ? start + batchSize : tracksToLoad.length;
      final paths = tracksToLoad.sublist(start, end);

      final batch = await trackLoader.loadTracks(paths.toSet());

      if (_disposed) return;

      _tracks.addAll(batch);
      _nextPathIndex = end;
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
}