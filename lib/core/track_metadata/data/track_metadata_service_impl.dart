import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_player/core/track_metadata/data/track_artwork_cache_data_source.dart';
import 'package:music_player/core/track_metadata/data/track_metadata_cache_data_source.dart';
import 'package:music_player/core/track_metadata/data/track_metadata_data_source.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/utils/cache.dart';
import 'package:path/path.dart' as p;

class TrackMetadataServiceImpl implements TrackMetadataService {
  static const Duration _saveDebounce = Duration(milliseconds: 400);

  final String cachePath;
  final String artworkCacheDirectory;

  final TrackMetadataDataSource _dataSource = TrackMetadataDataSource();
  final TrackMetadataCacheDataSource _persistentDataSource = TrackMetadataCacheDataSource();
  late final TrackArtworkCacheDataSource _artworkPersistentDataSource = TrackArtworkCacheDataSource();
  final Cache<String, TrackMetadata> _cache = Cache();

  final Map<String, Future<String?>> _pendingArtworkLoads = {};

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Timer? _saveTimer;
  bool _isSaveScheduled = false;

  TrackMetadataServiceImpl({
    required this.cachePath,
    required this.artworkCacheDirectory,
  });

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

  @override
  Future<String?> getTrackArtworkPath(String path) async {
    await _initialize();

    final existingRequest = _pendingArtworkLoads[path];

    if (existingRequest != null) return existingRequest;

    final future = _loadTrackArtwork(path);

    _pendingArtworkLoads[path] = future;

    try {
      return await future;
    } finally {
      _pendingArtworkLoads.remove(path);
    }
  }

  @override
  Future<String> getPlaceholderArtworkPath() async {
    final file = File(p.join(artworkCacheDirectory, 'placeholder_artwork.png'));
    await file.parent.create(recursive: true);

    if (!await file.exists()) {
      final byteData = await rootBundle.load('assets/icons/placeholder_artwork.png');
      await file.writeAsBytes(byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes));
    }

    return file.path;
  }

  Future<void> flushCache() async {
    _saveTimer?.cancel();
    _saveTimer = null;

    if (_isSaveScheduled) {
      _enqueueCacheSave();
    }

    await _pendingWrites;
  }

  Future<String?> _loadTrackArtwork(String path) async {
    var metadata = await getTrackMetadata(path);
    final cachedPath = metadata.imagePath;

    if (cachedPath != null) {
      final cachedFile = File(cachedPath);
      if (await cachedFile.exists()) {
        return cachedPath;
      } else {
        metadata = metadata.copyWith(imagePath: null);
        _cache.set(path, metadata);
        _scheduleCacheSave();
      }
    }

    final artworkCachePath = await _artworkPersistentDataSource.getCachedArtworkPath(artworkCacheDirectory, path);

    if (artworkCachePath != null) {
      _updateMetadataArtworkPath(path, metadata, artworkCachePath);
      return artworkCachePath;
    }

    final bytes = await _dataSource.loadTrackArtwork(path);

    if (bytes == null || bytes.isEmpty) {
      return null;
    }

    final imagePath = await _artworkPersistentDataSource.save(artworkCacheDirectory, path, bytes);

    metadata = _updateMetadataArtworkPath(path, metadata, imagePath);

    return imagePath;
  }

  TrackMetadata _updateMetadataArtworkPath(String path, TrackMetadata metadata, String imagePath) {
    final updatedMetadata = metadata.copyWith(imagePath: imagePath);

    _cache.set(path, updatedMetadata);
    _scheduleCacheSave();

    return updatedMetadata;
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

    _pendingWrites = _pendingWrites.catchError((error, stackTrace) {
      debugPrint('[TrackMetadataService] Failed to save cache at "$cachePath": $error');
      debugPrintStack(stackTrace: stackTrace);
    }).then((_) => _persistentDataSource.save(cachePath, snapshot));
  }
}