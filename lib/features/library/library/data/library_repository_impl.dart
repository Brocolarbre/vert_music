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
  final Cache<String, LibraryDirectory> _cache = Cache();

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Timer? _saveTimer;
  bool _isSaveScheduled = false;

  LibraryRepositoryImpl({required this.cachePath});

  @override
  Future<LibraryDirectory> getDirectories(String path) async {
    await _initialize();
    
    final cached = _cache.get(path);
    if (cached != null) {
      return cached;
    }

    final directories = await _dataSource.findDirectories(path);
    _cache.set(directories.path, directories);

    _scheduleCacheSave();

    return directories;
  }

  Future<void> _initialize() {
    return _initialization ??= _loadPersistentCache();
  }

  Future<void> _loadPersistentCache() async {
    final directories = await _persistentDataSource.load(cachePath);

    for (final directory in directories.values) {
      _restoreCache(directory);
    }
  }

  void _restoreCache(LibraryDirectory directory) {
    _cache.set(directory.path, directory);

    for (final subdirectory in directory.directories) {
      _restoreCache(subdirectory);
    }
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

    final snapshot = Map<String, LibraryDirectory>.from(_cache.data());

    _pendingWrites = _pendingWrites.then((_) => _persistentDataSource.save(cachePath, snapshot));
  }
}