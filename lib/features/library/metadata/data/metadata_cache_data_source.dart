import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/database/track_ids.dart';
import 'package:vert_music/features/library/metadata/data/metadata_mapper.dart';
import 'package:vert_music/features/library/metadata/domain/metadata.dart';

class MetadataCacheDataSource {
  final Database _database;

  const MetadataCacheDataSource(this._database);

  Future<Map<String, Metadata>> getAll() async {
    final rows = await _database.rawQuery('''
      SELECT t.path, m.title, m.artist, m.duration, m.image_path
      FROM metadata m
      JOIN tracks t ON t.id = m.track_id
    ''');

    return {
      for (final row in rows) row['path'] as String: MetadataMapper.fromRow(row),
    };
  }

  Future<Metadata?> get(String trackPath) async {
    final rows = await _database.rawQuery('''
      SELECT m.title, m.artist, m.duration, m.image_path
      FROM metadata m
      JOIN tracks t ON t.id = m.track_id
      WHERE t.path = ?
    ''', [trackPath]);

    if (rows.isEmpty) return null;

    return MetadataMapper.fromRow(rows.first);
  }

  Future<void> save(String trackPath, Metadata metadata) async {
    await _database.transaction((transaction) async {
      final trackId = await TrackIds.getOrCreate(transaction, trackPath);

      await transaction.insert(
        'metadata',
        MetadataMapper.toRow(trackId, metadata),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });
  }

  Future<void> delete(Iterable<String> trackPaths) async {
    final batch = _database.batch();

    for (final path in trackPaths) {
      batch.rawDelete('DELETE FROM metadata WHERE track_id = (SELECT id from tracks WHERE path = ?)', [path]);
    }

    await batch.commit(noResult: true);
  }
}