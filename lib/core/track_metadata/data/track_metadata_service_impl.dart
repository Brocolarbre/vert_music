import 'dart:async';

import 'package:music_player/core/track_metadata/data/track_metadata_cache_data_source.dart';
import 'package:music_player/core/track_metadata/data/track_metadata_data_source.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/utils/cache.dart';

class TrackMetadataServiceImpl implements TrackMetadataService {
  static const Duration _saveDebounce = Duration(milliseconds: 400);

  final String cachePath;

  final TrackMetadataDataSource _dataSource = TrackMetadataDataSource();
  final TrackMetadataCacheDataSource _persistentDataSource = TrackMetadataCacheDataSource();
  final Cache<String, TrackMetadata> _cache = Cache();

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Timer? _saveTimer;
  bool _isSaveScheduled = false;

  TrackMetadataServiceImpl({required this.cachePath});

  @override
  Future<TrackMetadata> getTrackMetadata(String path) async {
    await _initialize();

    final cached = _cache.get(path);
    if (cached != null) {
      return cached;
    }

    final metadata = await _dataSource.loadTrackMetadata(path);

    final existing = _cache.get(path);
    if (existing != null) {
      return existing;
    }

    _cache.set(path, metadata);
    _scheduleCacheSave();

    return metadata;
  }

  Future<void> flushCache() async {
    _saveTimer?.cancel();
    _saveTimer = null;

    if (_isSaveScheduled) {
      _enqueueCacheSave();
    }

    await _pendingWrites;
  }

  Future<void> _initialize() {
    return _initialization ??= _loadPersistentCache();
  }

  Future<void> _loadPersistentCache() async {
    final metadata = await _persistentDataSource.load(cachePath);

    for (final entry in metadata.entries) {
      _cache.set(entry.key, entry.value);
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

    final snapshot = Map<String, TrackMetadata>.from(_cache.data());

    _pendingWrites = _pendingWrites.then((_) => _persistentDataSource.save(cachePath, snapshot));
  }
}