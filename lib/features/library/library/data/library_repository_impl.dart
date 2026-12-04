import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/features/library/library/data/library_repository_cache_data_source.dart';
import 'package:vert_music/features/library/library/data/library_scanner.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_directory.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:path/path.dart' as p;

class LibraryRepositoryImpl implements LibraryRepository {
  final MusicDirectoryProvider _musicDirectoryProvider;
  final MetadataRepository _metadataRepository;
  final LibraryScanner _libraryScanner = LibraryScanner();
  final LibraryRepositoryCacheDataSource _persistentDataSource;

  final StreamController<LibraryChanges> _changes = StreamController<LibraryChanges>.broadcast();

  Future<Map<String, LibraryDirectory>>? _loading;
  Future<LibraryChanges>? _pendingSynchronization;
  bool _hasSynchronized = false;

  LibraryRepositoryImpl({
    required Database database,
    required this._musicDirectoryProvider,
    required this._metadataRepository,
  }) : _persistentDataSource = LibraryRepositoryCacheDataSource(database);

  @override
  Stream<LibraryChanges> get changes => _changes.stream;

  @override
  Future<LibraryChanges> synchronize() {
    _hasSynchronized = true;

    return _pendingSynchronization ??= _synchronize().whenComplete(() => _pendingSynchronization = null);
  }

  @override
  Future<LibraryDirectory> getDirectories(String path) async {
    final directories = await _directoriesByPath();
    return directories[path] ?? LibraryDirectory(path: path, tracks: {}, directories: {});
  }

  Future<LibraryChanges> _synchronize() async {
    final snapshot = await _libraryScanner.scanLibrary(_musicDirectoryProvider.getMusicDirectory());
    if (!snapshot.rootExists) return const LibraryChanges();

    final changes = await _persistentDataSource.apply(snapshot);

    if (!changes.isEmpty) {
      final renamed = changes.moved.entries.where((entry) => p.basenameWithoutExtension(entry.key) != p.basenameWithoutExtension(entry.value));
      final stale = <String>{
        ...changes.modified,
        for (final entry in renamed) ...[entry.key, entry.value],
      };

      if (stale.isNotEmpty) {
        await _metadataRepository.invalidate(stale);
      }

      _loading = null;
      _changes.add(changes);
    }

    return changes;
  }

  Future<Map<String, LibraryDirectory>> _directoriesByPath() async {
    final loading = _loading ??= _load();

    try {
      final directories = await loading;
      if (directories.isEmpty && identical(_loading, loading)) _loading = null;

      return directories;
    } catch (_) {
      if (identical(_loading, loading)) _loading = null;
      rethrow;
    }
  }

  Future<Map<String, LibraryDirectory>> _load() async {
    if (!await _persistentDataSource.hasData()) {
      await synchronize();
    } else if (!_hasSynchronized) {
      unawaited(_synchronizeInBackground());
    }

    return _persistentDataSource.readAll();
  }

  Future<void> _synchronizeInBackground() async {
    try {
      await synchronize();
    } catch (error, stackTrace) {
      debugPrint('Failed to synchronize the library: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}