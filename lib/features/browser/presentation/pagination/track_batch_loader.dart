import 'package:flutter/foundation.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';

class TrackBatchLoader extends ChangeNotifier {
  final int batchSize;
  final LoaderService loaderService;

  final List<Track> _tracks = [];
  List<String> _tracksToLoad;

  int _nextPathIndex = 0;
  int _generation = 0;

  bool _isLoading = false;
  bool _disposed = false;
  Object? _error;

  TrackBatchLoader({
    required List<String> tracksToLoad,
    required this.batchSize,
    required this.loaderService,
  }) : _tracksToLoad = List.unmodifiable(tracksToLoad) {
    assert(batchSize > 0);
  }

  List<Track> get tracks => List.unmodifiable(_tracks);
  List<String> get tracksToLoad => _tracksToLoad;

  bool get hasMore => _nextPathIndex < tracksToLoad.length;
  bool get isLoading => _isLoading;
  Object? get error => _error;

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }

  Future<void> loadNextBatch() async {
    if (_disposed || _isLoading || !hasMore) return;

    final generation = _generation;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final start = _nextPathIndex;
      final end = (start + batchSize).clamp(0, _tracksToLoad.length);
      final paths = _tracksToLoad.sublist(start, end);

      final batch = await loaderService.loadTracks(paths.toSet());

      if (_disposed || generation != _generation) return;

      _tracks.addAll(batch);
      _nextPathIndex = end;
    } catch (error) {
      if (!_disposed && generation == _generation) {
        _error = error;
      }
    } finally {
      if (!_disposed && generation == _generation) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void moveTrack(int oldIndex, int newIndex) {
    if (_disposed || oldIndex == newIndex) return;
    if (oldIndex < 0 || oldIndex >= _tracks.length) return;
    if (newIndex < 0 || newIndex >= _tracks.length) return;

    final track = _tracks.removeAt(oldIndex);
    _tracks.insert(newIndex, track);

    final paths = [..._tracksToLoad];
    final path = paths.removeAt(oldIndex);
    paths.insert(newIndex, path);
    _tracksToLoad = List.unmodifiable(paths);

    notifyListeners();
  }

  void removeTrack(String path) {
    if (_disposed) return;

    final index = _tracksToLoad.indexOf(path);
    if (index == -1) return;

    _tracksToLoad = List.unmodifiable([..._tracksToLoad]..removeAt(index));

    final alreadyLoadedCount = _tracks.length;
    _tracks.removeWhere((track) => track.path == path);

    if (_tracks.length != alreadyLoadedCount) _nextPathIndex--;

    notifyListeners();
  }

  void replaceTracksToLoad(List<String> tracks) {
    if (_disposed) return;

    _generation++;

    _tracksToLoad = List.unmodifiable(tracks);
    _tracks.clear();

    _nextPathIndex = 0;
    _isLoading = false;
    _error = null;

    notifyListeners();
  }
}