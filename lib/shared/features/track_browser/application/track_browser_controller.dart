import 'package:flutter/widgets.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';

enum TrackBrowserMode {
  tracks,
  folders,
}

class TrackBrowserController extends ChangeNotifier {
  final TrackRepository trackRepository;
  final TrackLoader trackLoader;
  final TrackBrowserMode mode;

  static const int batchSize = 10;

  int _generationToken = 0;
  bool _isLoading = false;
  Object? _error;

  String? _path;

  List<TrackDirectory> _directories = [];
  List<String> _trackPaths = [];
  final List<Track> _tracks = [];

  final List<String> _history = [];

  TrackBrowserController({
    required this.trackRepository,
    required this.trackLoader,
    required this.mode,
  });

  String? get path => _path;

  List<TrackDirectory> get directories => List.unmodifiable(_directories);
  List<Track> get tracks => List.unmodifiable(_tracks);
  List<String> get trackPaths => List.unmodifiable(_trackPaths);

  bool get isLoading => _isLoading;
  Object? get error => _error;

  bool get hasMore => _tracks.length < _trackPaths.length;
  bool get canGoBack => _history.isNotEmpty;

  Future<void> open(String path) async {
    if (_isLoading) {
      return;
    }

    final currentPath = _path;
    await _openPath(path);

    if (currentPath != null && currentPath != path && _path == path) {
      _history.add(currentPath);
    }
  }

  Future<void> goBack() async {
    if (_history.isEmpty) {
      return;
    }

    final path = _history.removeLast();
    await _openPath(path);
  }

  Future<void> _openPath(String path) async {
    if (_isLoading) {
      return;
    }

    final generationToken = ++_generationToken;

    _path = path;
    _directories = [];
    _trackPaths = [];
    _tracks.clear();
    _error = null;
    _isLoading = true;

    notifyListeners();

    try {
      final directoryFuture = trackRepository.getDirectories(path);

      final tracksFuture = switch (mode) {
        TrackBrowserMode.tracks => trackRepository.getTracks(path),
        TrackBrowserMode.folders => null,
      };

      final directory = await directoryFuture;
      
      if (generationToken != _generationToken) {
        return;
      }

      final trackPaths = switch (mode) {
        TrackBrowserMode.tracks => await tracksFuture!,
        TrackBrowserMode.folders => directory.tracks,
      };

      if (generationToken != _generationToken) {
        return;
      }

      _directories = directory.directories;
      _trackPaths = trackPaths;

      await _loadNextBatch(generationToken);

      if (generationToken != _generationToken) {
        return;
      }
    } catch (error) {
      if (generationToken != _generationToken) {
        return;
      }

      _error = error;
    } finally {
      if (generationToken == _generationToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadNextBatch() async {
    if (_isLoading || !hasMore) {
      return;
    }

    final generationToken = _generationToken;

    _isLoading = true;
    _error = null;
    
    notifyListeners();

    try {
      await _loadNextBatch(generationToken);
    } catch (error) {
      if (generationToken == _generationToken) {
        _error = error;
      }
    } finally {
      if (generationToken == _generationToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _loadNextBatch(int generationToken) async {
    final start = _tracks.length;

    final paths = _trackPaths.skip(start).take(batchSize).toList();
    if (paths.isEmpty) {
      return;
    }

    final batch = await trackLoader.loadTracks(paths);

    if (generationToken != _generationToken) {
      return;
    }

    _tracks.addAll(batch);
  }
}