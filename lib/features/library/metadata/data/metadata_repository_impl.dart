import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:music_player/features/library/metadata/data/artwork_cache_data_source.dart';
import 'package:music_player/features/library/metadata/data/metadata_cache_data_source.dart';
import 'package:music_player/features/library/metadata/data/metadata_data_source.dart';
import 'package:music_player/features/library/metadata/domain/metadata.dart';
import 'package:music_player/features/library/metadata/domain/metadata_repository.dart';
import 'package:music_player/core/utils/cache.dart';
import 'package:path/path.dart' as p;

class MetadataRepositoryImpl implements MetadataRepository {
  static const Duration _saveDebounce = Duration(milliseconds: 400);

  final String cachePath;
  final String artworkCacheDirectory;

  final MetadataDataSource _dataSource = MetadataDataSource();
  final MetadataCacheDataSource _persistentDataSource = MetadataCacheDataSource();
  late final ArtworkCacheDataSource _artworkPersistentDataSource = ArtworkCacheDataSource();
  final Cache<String, Metadata> _cache = Cache();

  final Map<String, Future<String?>> _pendingArtworkLoads = {};

  Future<void>? _initialization;
  Future<void> _pendingWrites = Future.value();

  Timer? _saveTimer;
  bool _isSaveScheduled = false;

  MetadataRepositoryImpl({
    required this.cachePath,
    required this.artworkCacheDirectory,
  });

  @override
  Future<Metadata> getMetadata(String track) async {
    await _initialize();

    final cached = _cache.get(track);
    if (cached != null) {
      return cached;
    }

    final metadata = await _dataSource.loadMetadata(track);

    final existing = _cache.get(track);
    if (existing != null) {
      return existing;
    }

    _cache.set(track, metadata);
    _scheduleCacheSave();

    return metadata;
  }

  @override
  Future<String?> getArtworkPath(String track) async {
    await _initialize();

    final existingRequest = _pendingArtworkLoads[track];

    if (existingRequest != null) return existingRequest;

    final future = _loadArtwork(track);

    _pendingArtworkLoads[track] = future;

    try {
      return await future;
    } finally {
      _pendingArtworkLoads.remove(track);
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

  Future<String?> _loadArtwork(String path) async {
    var metadata = await getMetadata(path);
    final cachedPath = metadata.imagePath;

    if (cachedPath != null) {
      final cachedFile = File(cachedPath);

      if (await cachedFile.exists()) {
        return cachedPath;
      }

      metadata = metadata.copyWith(imagePath: null);
      _cache.set(path, metadata);
      _scheduleCacheSave();
    }

    final artworkCachePath = await _artworkPersistentDataSource.getCachedArtworkPath(artworkCacheDirectory, path);

    if (artworkCachePath != null) {
      _updateMetadataArtworkPath(path, metadata, artworkCachePath);
      return artworkCachePath;
    }

    try {
      final bytes = await _dataSource.loadArtwork(path);

      if (bytes == null || bytes.isEmpty) {
        return null;
      }

      final imagePath = await _artworkPersistentDataSource.save(artworkCacheDirectory, path, bytes);

      if (imagePath == null) {
        return null;
      }

      _updateMetadataArtworkPath(path, metadata, imagePath);

      return imagePath;
    } catch (error, stackTrace) {
      debugPrint('Failed to load artwork for "$path": $error');
      debugPrintStack(stackTrace: stackTrace);

      return null;
    }
  }

  Metadata _updateMetadataArtworkPath(String path, Metadata metadata, String imagePath) {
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

    final snapshot = Map<String, Metadata>.from(_cache.data());

    _pendingWrites = _pendingWrites.catchError((error, stackTrace) {
      debugPrint('Failed to save cache at "$cachePath": $error');
      debugPrintStack(stackTrace: stackTrace);
    }).then((_) => _persistentDataSource.save(cachePath, snapshot));
  }
}