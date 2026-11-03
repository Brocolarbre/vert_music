import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:music_player/core/track_repository/data/track_repository_cache_data_source.dart';
import 'package:music_player/core/track_repository/data/track_repository_data_source.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/utils/cache.dart';
import 'package:music_player/utils/permission_utils.dart';
import 'package:permission_handler/permission_handler.dart';

class TrackRepositoryImpl implements TrackRepository {
  static const Duration _saveDebounce = Duration(milliseconds: 400);

  final String cachePath;

  final TrackRepositoryDataSource _dataSource = TrackRepositoryDataSource();
  final TrackRepositoryCacheDataSource _persistentDataSource = TrackRepositoryCacheDataSource();
  final Cache<String, List<String>> _trackCache = Cache();
  final Cache<String, TrackDirectory> _directoryCache = Cache();

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Timer? _saveTimer;
  bool _isSaveScheduled = false;

  TrackRepositoryImpl({required this.cachePath});

  @override
  Future<List<String>> getTracks(String path) async {
    await _initialize();

    final cached = _trackCache.get(path);
    if (cached != null) {
      return cached;
    }

    if (!await PermissionUtils.requestPermission(Permission.audio)) {
      throw Exception('No audio permission');
    }

    final tracks = await _dataSource.findTracks(path);
    _trackCache.set(path, tracks);

    return tracks;
  }

  @override
  Future<TrackDirectory> getDirectories(String path) async {
    await _initialize();
    
    final cached = _directoryCache.get(path);
    if (cached != null) {
      return cached;
    }

    if (!await PermissionUtils.requestPermission(Permission.audio)) {
      throw Exception('No audio permission');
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

  void _restoreTrackCache(TrackDirectory directory) {
    _trackCache.set(directory.path, _collectTracks(directory));
    _directoryCache.set(directory.path, directory);

    for (final subdirectory in directory.directories) {
      _restoreTrackCache(subdirectory);
    }
  }

  List<String> _collectTracks(TrackDirectory directory) {
    return [
      ...directory.tracks,
      for (final subdirectory in directory.directories)
        ..._collectTracks(subdirectory),
    ];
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

    final snapshot = Map<String, TrackDirectory>.from(_directoryCache.data());

    _pendingWrites = _pendingWrites.then((_) => _persistentDataSource.save(cachePath, snapshot));
  }
}