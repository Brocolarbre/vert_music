import 'package:flutter/widgets.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';

class TrackBrowserController extends ChangeNotifier {
  final TrackRepository trackRepository;
  final TrackLoader trackLoader;

  static const int batchSize = 10;
  bool _isLoading = false;
  Object? _error;
  int _loadedTrackCount = 0;
  List<String> _trackPaths = [];
  final List<Track> _tracks = [];

  TrackBrowserController({
    required this.trackRepository,
    required this.trackLoader,
  });

  List<Track> get tracks => List.unmodifiable(_tracks);
  List<String> get trackPaths => List.unmodifiable(_trackPaths);
  bool get isLoading => _isLoading;
  Object? get error => _error;

  Future<void> initialize(String path) async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _trackPaths = await trackRepository.getTracks(path);
      await _loadNextBatch();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadNextBatch() async {
    if (_isLoading || _loadedTrackCount >= _trackPaths.length) {
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _loadNextBatch();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadNextBatch() async {
    final trackPaths = _trackPaths.skip(_loadedTrackCount).take(batchSize).toList();
    final batch = await trackLoader.loadTracks(trackPaths);

    _tracks.addAll(batch);
    _loadedTrackCount += batch.length;
  }
}