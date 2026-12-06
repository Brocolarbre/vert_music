import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:vert_music/features/browser/domain/track_browser_mode.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/browser/domain/track_sorting_storage.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:vert_music/features/settings/domain/settings_repository.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/library/domain/library_directory.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/permission/domain/permission_denied_exception.dart';

class BrowserController extends ChangeNotifier {
  final PermissionService permissionService;
  final SettingsRepository settingsRepository;
  final LibraryRepository libraryRepository;
  late final PagedTrackListController pagedTrackListController;

  final BrowserMode mode;
  final List<String> _history = [];

  int _generationToken = 0;
  bool _isLoading = false;
  bool _disposed = false;
  Object? _error;

  String? _path;

  Set<LibraryDirectory> _directories = {};
  Set<String> _trackPaths = {};

  StreamSubscription<LibraryChanges>? _librarySubscription;

  BrowserController({
    required this.permissionService,
    required this.settingsRepository,
    required LoaderService loaderService,
    required MetadataRepository metadataRepository,
    required TrackSortingRepository trackSortingRepository,
    required this.libraryRepository,
    required SettingsController settingsController,
    required this.mode,
  }) {
    pagedTrackListController = PagedTrackListController(
      loaderService: loaderService,
      metadataRepository: metadataRepository,
      batchSize: settingsController.settings.loadBatchSize,
      sorting: TrackSorting.alphabeticalAscending,
      sortingStorage: TrackSortingStorage.screen(trackSortingRepository, mode.name),
    );

    pagedTrackListController.addListener(_onPagedTrackListChanged);
    _librarySubscription = libraryRepository.changes.listen(_onLibraryChanged);
  }

  String? get path => _path;
  bool get canGoBack => _history.isNotEmpty;
  List<LibraryDirectory> get directories => List.unmodifiable(_directories);
  List<String> get trackPaths => List.unmodifiable(_trackPaths);
  List<Track> get tracks => pagedTrackListController.tracks;
  TrackSorting get sorting => pagedTrackListController.sorting;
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

    _librarySubscription?.cancel();

    super.dispose();
  }

  Future<void> setSorting(TrackSorting sorting) => pagedTrackListController.setSorting(sorting);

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

  Future<void> openApplicationSettings() async {
    await settingsRepository.openApplicationSettings();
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
      await permissionService.requestAudioAccess();

      final directory = await libraryRepository.getDirectories(path);

      if (_disposed || generationToken != _generationToken) return false;

      final paths = switch (mode) {
        BrowserMode.tracks => directory.allTracks,
        BrowserMode.folders => directory.tracks,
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

  Future<void> _onLibraryChanged(LibraryChanges changes) async {
    final currentPath = _path;

    if (_disposed || _isLoading || currentPath == null) return;

    final token = _generationToken;

    try {
      final directory = await libraryRepository.getDirectories(currentPath);
      if (_disposed || token != _generationToken) return;

      final paths = switch (mode) {
        BrowserMode.tracks => directory.allTracks,
        BrowserMode.folders => directory.tracks,
      };

      final pathsChanged = !setEquals(paths, _trackPaths);
      final contentChanged = changes.modified.any(_trackPaths.contains);

      _directories = directory.directories;
      _trackPaths = paths;
      notifyListeners();

      if (pathsChanged || contentChanged) {
        await pagedTrackListController.load(paths);
      }
    } catch (error, stackTrace) {
      debugPrint('Failed to refresh after a library change: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> synchronizeLibrary() async {
    try {
      await libraryRepository.synchronize();
    } catch (error, stackTrace) {
      debugPrint('Failed to synchronize the library: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}