import 'dart:async';

import 'package:music_player/features/library/library/data/library_repository_cache_data_source.dart';
import 'package:music_player/features/library/library/data/library_repository_data_source.dart';
import 'package:music_player/features/library/library/domain/library_directory.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/core/utils/cache.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  static const Duration _saveDebounce = Duration(milliseconds: 400);

  final String cachePath;

  final LibraryRepositoryDataSource _dataSource = LibraryRepositoryDataSource();
  final LibraryRepositoryCacheDataSource _persistentDataSource = LibraryRepositoryCacheDataSource();
  final Cache<String, Set<String>> _trackCache = Cache();
  final Cache<String, LibraryDirectory> _directoryCache = Cache();

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Timer? _saveTimer;
  bool _isSaveScheduled = false;

  LibraryRepositoryImpl({required this.cachePath});

  @override
  Future<Set<String>> getTracks(String path) async {
    await _initialize();

    final cached = _trackCache.get(path);
    if (cached != null) {
      return cached;
    }

    final tracks = await _dataSource.findTracks(path);
    _trackCache.set(path, tracks);

    return tracks;
  }

  @override
  Future<LibraryDirectory> getDirectories(String path) async {
    await _initialize();
    
    final cached = _directoryCache.get(path);
    if (cached != null) {
      return cached;
    }

    final directories = await _dataSource.findDirectories(path);
    _directoryCache.set(directories.path, directories);

    _scheduleCacheSave();

    return directories;
  }

  Future<void> _initialize() {
    return _initialization ??= _loadPersistentCache();
  }

  Future<void> _loadPersistentCache() async {
    final directories = await _persistentDataSource.load(cachePath);

    for (final directory in directories.values) {
      _restoreTrackCache(directory);
    }
  }

  void _restoreTrackCache(LibraryDirectory directory) {
    _trackCache.set(directory.path, _collectTracks(directory));
    _directoryCache.set(directory.path, directory);

    for (final subdirectory in directory.directories) {
      _restoreTrackCache(subdirectory);
    }
  }

  Set<String> _collectTracks(LibraryDirectory directory) {
    return {
      ...directory.tracks,
      for (final subdirectory in directory.directories)
        ..._collectTracks(subdirectory),
    };
  }

  void _scheduleCacheSave() {
    _isSaveScheduled = true;

    _saveTimer?.cancel();
    _saveTimer = Timer(_saveDebounce, () {
      _saveTimer = null;
      _enqueueCacheSave();
    });
  }

  void _enqueueCacheSave() {
    if (!_isSaveScheduled) return;

    _isSaveScheduled = false;

    final snapshot = Map<String, LibraryDirectory>.from(_directoryCache.data());

    _pendingWrites = _pendingWrites.then((_) => _persistentDataSource.save(cachePath, snapshot));
  }
}