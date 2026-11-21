import 'package:flutter/foundation.dart';
import 'package:music_player/features/browser/domain/track_browser_mode.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/library/domain/library_directory.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/features/library/permission/domain/permission_denied_exception.dart';
import 'package:permission_handler/permission_handler.dart';

class TrackBrowserController extends ChangeNotifier {
  final PermissionService permissionService;
  final LibraryRepository libraryRepository;
  late final PagedTrackListController pagedTrackListController;

  final TrackBrowserMode mode;
  final List<String> _history = [];

  int _generationToken = 0;
  bool _isLoading = false;
  bool _disposed = false;
  Object? _error;

  String? _path;

  Set<LibraryDirectory> _directories = {};
  Set<String> _trackPaths = {};


  TrackBrowserController({
    required this.permissionService,
    required LoaderService loaderService,
    required this.libraryRepository,
    required SettingsController settingsController,
    required this.mode,
  }) {
    pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      batchSize: settingsController.settings.loadBatchSize,
    );

    pagedTrackListController.addListener(_onPagedTrackListChanged);
  }

  String? get path => _path;
  bool get canGoBack => _history.isNotEmpty;
  List<LibraryDirectory> get directories => List.unmodifiable(_directories);
  List<String> get trackPaths => List.unmodifiable(_trackPaths);
  List<Track> get tracks => pagedTrackListController.tracks;
  bool get isLoading => _isLoading || pagedTrackListController.isLoading;
  bool get hasMore => pagedTrackListController.hasMore;
  Object? get error => _error ?? pagedTrackListController.error;

  PermissionDeniedException? get permissionError {
    final currentError = error;
    return currentError is PermissionDeniedException ? currentError : null;
  }

  bool get requiresApplicationSettings => permissionError?.isPermanentlyDenied ?? false;

  @override
  void dispose() {
    _disposed = true;
    _generationToken++;

    pagedTrackListController.removeListener(_onPagedTrackListChanged);
    pagedTrackListController.dispose();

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

  Future<void> retry() async {
    final currentPath = _path;

    if (currentPath == null || _disposed) return;

    await _openPath(currentPath);
  }

  Future<bool> _openPath(String path) async {
    if (_disposed) return false;

    final generationToken = ++_generationToken;

    _isLoading = true;
    _error = null;
    _path = path;
    _directories = {};
    _trackPaths = {};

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

      await pagedTrackListController.load(paths, loadUntilScrollable: false);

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

  void _onPagedTrackListChanged() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}