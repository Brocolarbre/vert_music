import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/utils/worker_pool.dart';
import 'package:vert_music/features/library/metadata/data/artwork_cache_data_source.dart';
import 'package:vert_music/features/library/metadata/data/metadata_cache_data_source.dart';
import 'package:vert_music/features/library/metadata/data/metadata_data_source.dart';
import 'package:vert_music/features/library/metadata/domain/metadata.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/core/utils/cache.dart';
import 'package:path/path.dart' as p;

class MetadataRepositoryImpl implements MetadataRepository {
  static const int _fileReadConcurrency = 16;

  final String artworkCacheDirectory;

  final MetadataDataSource _dataSource;
  final MetadataCacheDataSource _persistentDataSource;
  final ArtworkCacheDataSource _artworkPersistentDataSource = ArtworkCacheDataSource();
  final Cache<String, Metadata> _cache = Cache();

  final Map<String, Future<String?>> _pendingArtworkLoads = {};

  MetadataRepositoryImpl({
    required Database database,
    required WorkerPool workerPool,
    required this.artworkCacheDirectory,
  })
    : _dataSource = MetadataDataSource(workerPool),
      _persistentDataSource = MetadataCacheDataSource(database);

  @override
  Future<Map<String, Metadata>> getMetadataFor(Iterable<String> tracks) async {
    final result = <String, Metadata>{};
    final missing = <String>[];

    for (final track in tracks) {
      final cached = _cache.get(track);

      if (cached != null) {
        result[track] = cached;
      } else {
        missing.add(track);
      }
    }

    if (missing.isEmpty) return result;

    final stored = await _persistentDataSource.getAll();
    final unknown = <String>[];

    for (final track in missing) {
      final metadata = stored[track];

      if (metadata != null) {
        result[track] = _remember(track, metadata);
      } else {
        unknown.add(track);
      }
    }

    for (var i = 0; i < unknown.length; i += _fileReadConcurrency) {
      final group = unknown.skip(i).take(_fileReadConcurrency).toList();
      final loaded = await Future.wait(group.map(getMetadata));

      for (var j = 0; j < group.length; j++) {
        result[group[j]] = loaded[j];
      }
    }

    return result;
  }

  @override
  Future<Metadata> getMetadata(String track) async {
    final cached = _cache.get(track);
    if (cached != null) return cached;

    final stored = await _persistentDataSource.get(track);
    if (stored != null) return _remember(track, stored);

    final metadata = await _dataSource.loadMetadata(track);

    final result = _remember(track, metadata);
    unawaited(_persist(track, result));

    return result;
  }

  @override
  Future<String?> getArtworkPath(String track) async {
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

  @override
  Future<void> invalidate(Iterable<String> tracks) async {
    final paths = tracks.toList();

    for (final track in paths) {
      _cache.invalidate(track);
    }

    await _persistentDataSource.delete(paths);

    for (final track in paths) {
      await _artworkPersistentDataSource.delete(artworkCacheDirectory, track);
    }
  }

  Future<String?> _loadArtwork(String path) async {
    var metadata = await getMetadata(path);
    final cachedPath = metadata.imagePath;

    if (cachedPath != null) {
      final cachedFile = File(cachedPath);
      if (await cachedFile.exists()) return cachedPath;

      metadata = metadata.copyWith(imagePath: null);
      _cache.set(path, metadata);
      unawaited(_persist(path, metadata));
    }

    final artworkCachePath = await _artworkPersistentDataSource.getCachedArtworkPath(artworkCacheDirectory, path);

    if (artworkCachePath != null) {
      _updateMetadataArtworkPath(path, metadata, artworkCachePath);
      return artworkCachePath;
    }

    try {
      final bytes = await _dataSource.loadArtwork(path);
      if (bytes == null || bytes.isEmpty) return null;

      final imagePath = await _artworkPersistentDataSource.save(artworkCacheDirectory, path, bytes);
      if (imagePath == null) return null;

      _updateMetadataArtworkPath(path, metadata, imagePath);
      return imagePath;
    } catch (error, stackTrace) {
      debugPrint('Failed to load artwork for "$path": $error');
      debugPrintStack(stackTrace: stackTrace);

      return null;
    }
  }

  void _updateMetadataArtworkPath(String path, Metadata metadata, String imagePath) {
    final updatedMetadata = metadata.copyWith(imagePath: imagePath);

    _cache.set(path, updatedMetadata);
    unawaited(_persist(path, updatedMetadata));
  }

  Metadata _remember(String track, Metadata metadata) {
    final existing = _cache.get(track);
    if (existing != null) return existing;

    _cache.set(track, metadata);
    return metadata;
  }

  Future<void> _persist(String track, Metadata metadata) async {
    try {
      await _persistentDataSource.save(track, metadata);
    } catch (error, stackTrace) {
      debugPrint('Failed to save metadata for "$track": $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}