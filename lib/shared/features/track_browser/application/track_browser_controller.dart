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

  String? _path;

  List<String> _trackPaths = [];
  final List<Track> _tracks = [];

  TrackBrowserController({
    required this.trackRepository,
    required this.trackLoader,
  });

  String? get path => _path;

  List<Track> get tracks => List.unmodifiable(_tracks);
  List<String> get trackPaths => List.unmodifiable(_trackPaths);

  bool get isLoading => _isLoading;
  Object? get error => _error;

  bool get hasMore => _tracks.length < _trackPaths.length;

  Future<void> open(String path) async {
    if (_isLoading) {
      return;
    }

    _path = path;
    _trackPaths = [];
    _tracks.clear();
    _error = null;

    notifyListeners();

    _isLoading = true;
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
    if (_isLoading || !hasMore) {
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
    final start = _tracks.length;

    final paths = _trackPaths.skip(start).take(batchSize).toList();
    if (paths.isEmpty) {
      return;
    }

    final batch = await trackLoader.loadTracks(paths);

    _tracks.addAll(batch);
  }
}