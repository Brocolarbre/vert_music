import 'package:flutter/widgets.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/shared/features/track_browser/application/track_batch_loader.dart';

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
  bool _disposed = false;

  String? _path;

  List<TrackDirectory> _directories = [];
  List<String> _trackPaths = [];

  TrackBatchLoader? _batchLoader;

  final List<String> _history = [];

  TrackBrowserController({
    required this.trackRepository,
    required this.trackLoader,
    required this.mode,
  });

  String? get path => _path;

  List<TrackDirectory> get directories => List.unmodifiable(_directories);
  List<Track> get tracks => _batchLoader?.tracks ?? const [];
  List<String> get trackPaths => List.unmodifiable(_trackPaths);

  bool get isLoading => _isLoading || (_batchLoader?.isLoading ?? false);
  Object? get error => _error ?? _batchLoader?.error;

  bool get hasMore => _batchLoader?.hasMore ?? false;
  bool get canGoBack => _history.isNotEmpty;

  void _onBatchLoaderChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  void _replaceBatchLoader(TrackBatchLoader? loader) {
    final previous = _batchLoader;

    previous?.removeListener(_onBatchLoaderChanged);
    _batchLoader = loader;
    previous?.dispose();

    loader?.addListener(_onBatchLoaderChanged);
  }

  Future<void> open(String path) async {
    if (isLoading) return;

    final currentPath = _path;
    await _openPath(path);

    if (currentPath != null && currentPath != path && _path == path) {
      _history.add(currentPath);
    }
  }

  Future<void> goBack() async {
    if (_history.isEmpty) return;

    final path = _history.removeLast();
    await _openPath(path);
  }

  Future<void> _openPath(String path) async {
    if (_isLoading) return;

    final generationToken = ++_generationToken;

    _path = path;
    _directories = [];
    _trackPaths = [];
    _error = null;

    _replaceBatchLoader(null);

    _isLoading = true;
    notifyListeners();

    try {
      final directoryFuture = trackRepository.getDirectories(path);

      final tracksFuture = switch (mode) {
        TrackBrowserMode.tracks => trackRepository.getTracks(path),
        TrackBrowserMode.folders => null,
      };

      final directory = await directoryFuture;
      
      if (generationToken != _generationToken) return;

      final paths = switch (mode) {
        TrackBrowserMode.tracks => await tracksFuture!,
        TrackBrowserMode.folders => directory.tracks,
      };

      if (generationToken != _generationToken) return;

      _directories = directory.directories;
      _trackPaths = paths;

      final batchLoader = TrackBatchLoader(
        tracksToLoad: paths,
        batchSize: batchSize,
        trackLoader: trackLoader,
      );

      _replaceBatchLoader(batchLoader);

      await batchLoader.loadNextBatch();

      if (generationToken != _generationToken) return;
    } catch (error) {
      if (generationToken != _generationToken) return;

      _error = error;
    } finally {
      if (!_disposed && generationToken == _generationToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadNextBatch() async {
    if (_isLoading || !hasMore) return;

    await _batchLoader?.loadNextBatch();
  }

  @override
  void dispose() {
    _disposed = true;
    _generationToken++;

    _batchLoader?.removeListener(_onBatchLoaderChanged);
    _batchLoader?.dispose();
    _batchLoader = null;

    super.dispose();
  }
}