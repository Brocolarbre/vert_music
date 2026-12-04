import 'package:path/path.dart' as p;
import 'package:sqflite/sqlite_api.dart';
import 'package:vert_music/core/database/id_generator.dart';
import 'package:vert_music/features/library/library/data/library_scanner.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_directory.dart';

class LibraryRepositoryCacheDataSource {
  static const Duration _missingRetention = Duration(days: 30);

  final Database _database;

  const LibraryRepositoryCacheDataSource(this._database);

  Future<bool> hasData() async {
    final rows = await _database.rawQuery('SELECT 1 FROM directories LIMIT 1');
    return rows.isNotEmpty;
  }

  Future<Map<String, LibraryDirectory>> readAll() async {
    return _database.transaction((transaction) async {
      final directoryRows = await transaction.rawQuery('SELECT id, path, parent_id FROM directories ORDER BY path');
      final trackRows = await transaction.rawQuery('SELECT path, directory_id FROM tracks WHERE directory_id IS NOT NULL ORDER BY path');

      final tracksByDirectory = <String, Set<String>>{};
      for (final row in trackRows) {
        tracksByDirectory.putIfAbsent(row['directory_id'] as String, () => <String>{}).add(row['path'] as String);
      }

      final byId = <String, LibraryDirectory>{};
      for (final row in directoryRows) {
        final id = row['id'] as String;
        byId[id] = LibraryDirectory(
          path: row['path'] as String,
          tracks: tracksByDirectory[id] ?? <String>{},
          directories: <LibraryDirectory>{},
        );
      }

      for (final row in directoryRows) {
        final parentId = row['parent_id'] as String?;
        if (parentId != null) {
          byId[parentId]?.directories.add(byId[row['id'] as String]!);
        }
      }

      return {
        for (final directory in byId.values) directory.path: directory,
      };
    });
  }

  Future<LibraryChanges> apply(LibrarySnapshot snapshot) {
    return _database.transaction((transaction) async {
      final now = DateTime.now().millisecondsSinceEpoch;
      final batch = transaction.batch();

      final directoryRows = await transaction.rawQuery('SELECT id, path FROM directories');
      final directoryIds = {
        for (final row in directoryRows) row['path'] as String: row['id'] as String,
      };

      final addedDirectories = snapshot.directories.where((path) => !directoryIds.containsKey(path)).toList()..sort((a, b) => a.length.compareTo(b.length));
      for (final path in addedDirectories) {
        final id = IdGenerator.generate();
        directoryIds[path] = id;

        batch.insert('directories', {
          'id': id,
          'path': path,
          'parent_id': directoryIds[p.dirname(path)],
        });
      }

      final removedDirectories = directoryIds.keys.where((path) => !snapshot.directories.contains(path)).toList();

      final trackRows = await transaction.rawQuery('SELECT id, path, directory_id, size, modified_at, missing_since FROM tracks');
      final known = {
        for (final row in trackRows) row['path'] as String: row,
      };

      final addedTracks = <String>{};
      final modifiedTracks = <String>{};
      final unknownFiles = <ScannedFile>[];

      for (final file in snapshot.files) {
        final row = known[file.path];
        final directoryId = directoryIds[p.dirname(file.path)];

        if (row == null) {
          unknownFiles.add(file);
          continue;
        }

        final hadFingerprint = row['size'] != null;
        final wasMissing = row['missing_since'] != null;
        final hasChanged = hadFingerprint && (row['size'] != file.size || row['modified_at'] != file.modifiedAt);

        if (hasChanged) modifiedTracks.add(file.path);
        if (wasMissing) addedTracks.add(file.path);

        final needsUpdate = hasChanged || wasMissing || !hadFingerprint || row['directory_id'] != directoryId || row['modified_at'] != file.modifiedAt;

        if (needsUpdate) {
          batch.update(
            'tracks',
            {
              'directory_id': directoryId,
              'size': file.size,
              'modified_at': file.modifiedAt,
              'missing_since': null,
            },
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      }

      final scannedPaths = snapshot.files.map((file) => file.path).toSet();
      final goneTracks = trackRows.where((row) => !scannedPaths.contains(row['path']));

      String fingerprint(Object? size, Object? modifiedAt) => '$size:$modifiedAt';

      final goneByFingerprint = <String, List<Map<String, Object?>>>{};
      for (final row in goneTracks) {
        if (row['size'] == null) continue;
        goneByFingerprint.putIfAbsent(fingerprint(row['size'], row['modified_at']), () => []).add(row);
      }

      final unknownByFingerprint = <String, List<ScannedFile>>{};
      for (final file in unknownFiles) {
        unknownByFingerprint.putIfAbsent(fingerprint(file.size, file.modifiedAt), () => []).add(file);
      }

      final movedTracks = <String, String>{};
      final movedTrackIds = <String>{};
      final movedTrackNewPaths = <String>{};

      for (final entry in unknownByFingerprint.entries) {
        final candidates = goneByFingerprint[entry.key];
        if (candidates == null || candidates.length != 1 || entry.value.length != 1) continue;

        final row = candidates.first;
        final file = entry.value.first;

        movedTracks[row['path'] as String] = file.path;
        movedTrackIds.add(row['id'] as String);
        movedTrackNewPaths.add(file.path);

        batch.update(
          'tracks',
          {
            'path': file.path,
            'directory_id': directoryIds[p.dirname(file.path)],
            'missing_since': null,
          },
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }

      for (final file in unknownFiles) {
        if (movedTrackNewPaths.contains(file.path)) continue;

        addedTracks.add(file.path);

        batch.insert(
          'tracks',
          {
            'id': IdGenerator.generate(),
            'path': file.path,
            'directory_id': directoryIds[p.dirname(file.path)],
            'size': file.size,
            'modified_at': file.modifiedAt,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      final removedTracks = <String>{};

      for (final row in goneTracks) {
        if (movedTrackIds.contains(row['id'])) continue;
        if (row['missing_since'] != null) continue;

        removedTracks.add(row['path'] as String);

        batch.update(
          'tracks',
          {'missing_since': now, 'directory_id': null},
          where: 'id = ?',
          whereArgs: [row['id']],
        );
      }

      for (final path in removedDirectories) {
        batch.delete('directories', where: 'path = ?', whereArgs: [path]);
      }

      batch.delete(
        'tracks',
        where: 'missing_since IS NOT NULL AND missing_since < ?',
        whereArgs: [now - _missingRetention.inMilliseconds],
      );

      await batch.commit(noResult: true);

      return LibraryChanges(
        added: addedTracks,
        removed: removedTracks,
        modified: modifiedTracks,
        moved: movedTracks,
        directoriesChanged: addedDirectories.isNotEmpty || removedDirectories.isNotEmpty,
      );
    });
  }
}