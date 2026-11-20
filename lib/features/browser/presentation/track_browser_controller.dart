import 'package:flutter/foundation.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/library/domain/library_directory.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/features/browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/features/library/permission/domain/permission_denied_exception.dart';
import 'package:permission_handler/permission_handler.dart';

class TrackBrowserController extends ChangeNotifier {
  final PermissionService permissionService;
  final LoaderService loaderService;
  final LibraryRepository libraryRepository;
  final SettingsController settingsController;

  final TrackBrowserMode mode;

  int _generationToken = 0;
  bool _isLoading = false;
  bool _disposed = false;
  Object? _error;

  String? _path;

  Set<LibraryDirectory> _directories = {};
  Set<String> _trackPaths = {};

  TrackBatchLoader? _batchLoader;

  final List<String> _history = [];

  TrackBrowserController({
    required this.permissionService,
    required this.loaderService,
    required this.libraryRepository,
    required this.settingsController,
    required this.mode,
  });

  String? get path => _path;

  List<LibraryDirectory> get directories => List.unmodifiable(_directories);
  List<String> get trackPaths => List.unmodifiable(_trackPaths);
  List<Track> get tracks => _batchLoader?.tracks ?? const <Track>[];

  bool get isLoading => _isLoading || (_batchLoader?.isLoading ?? false);
  Object? get error => _error ?? _batchLoader?.error;

  bool get hasMore => _batchLoader?.hasMore ?? false;
  bool get canGoBack => _history.isNotEmpty;

  PermissionDeniedException? get permissionError {
    final currentError = error;
    return currentError is PermissionDeniedException ? currentError : null;
  }

  bool get requiresApplicationSettings => permissionError?.isPermanentlyDenied ?? false;

  @override
  void dispose() {
    _disposed = true;
    _generationToken++;

    _batchLoader?.removeListener(_onBatchLoaderChanged);
    _batchLoader?.dispose();
    _batchLoader = null;

    super.dispose();
  }

  Future<void> open(String path) async {
    if (_path == path && _error == null) return;

    final previousPath = _path;
    final opened = await _openPath(path);

    if (opened && previousPath != null && previousPath != path) {
      _history.add(previousPath);
    }
  }

  Future<void> goBack() async {
    if (_history.isEmpty) return;

    final previousPath = _history.removeLast();
    final opened = await _openPath(previousPath);
    
    if (!opened && !_disposed) {
      _history.add(previousPath);
    }
  }

  Future<void> loadNextBatch() async {
    if (_isLoading || !hasMore) return;

    await _batchLoader?.loadNextBatch();
  }

  Future<void> retry() async {
    final currentPath = _path;

    if (currentPath == null || _disposed) return;

    await _openPath(currentPath);
  }

  void _onBatchLoaderChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<bool> _openPath(String path) async {
    if (_disposed) return false;

    final generationToken = ++_generationToken;

    _isLoading = true;
    _error = null;
    _path = path;
    _directories = {};
    _trackPaths = {};

    _replaceBatchLoader(null);

    notifyListeners();

    try {
      await permissionService.request(Permission.audio);

      final directory = await libraryRepository.getDirectories(path);

      if (_disposed || generationToken != _generationToken) return false;

      final paths = switch (mode) {
        TrackBrowserMode.tracks => await libraryRepository.getTracks(path),
        TrackBrowserMode.folders => directory.tracks,
      };

      if (_disposed || generationToken != _generationToken) return false;

      _directories = directory.directories;
      _trackPaths = paths;

      final batchLoader = TrackBatchLoader(
        tracksToLoad: paths.toList(),
        batchSize: settingsController.settings.loadBatchSize,
        loaderService: loaderService,
      );

      _replaceBatchLoader(batchLoader);

      await batchLoader.loadNextBatch();

      if (_disposed || generationToken != _generationToken) return false;

      return true;
    } catch (error) {
      if (_disposed || generationToken != _generationToken) return false;

      _error = error;
      return true;
    } finally {
      if (!_disposed && generationToken == _generationToken) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  void _replaceBatchLoader(TrackBatchLoader? loader) {
    final previous = _batchLoader;

    previous?.removeListener(_onBatchLoaderChanged);
    _batchLoader = loader;
    previous?.dispose();

    loader?.addListener(_onBatchLoaderChanged);
  }
}