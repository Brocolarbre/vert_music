import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/database/track_ids.dart';

class FavoriteDataSource {
  final Database _database;

  const FavoriteDataSource(this._database);

  Future<Set<String>> getAll() async {
    final rows = await _database.rawQuery('''
      SELECT t.path
      FROM favorites f
      JOIN tracks t ON t.id = f.track_id
      WHERE missing_since IS NULL
    ''');

    return rows.map((row) => row['path'] as String).toSet();
  }

  Future<bool> isFavorite(String path) async {
    final rows = await _database.rawQuery('''
      SELECT 1
      FROM favorites f
      JOIN tracks t ON t.id = f.track_id
      WHERE t.path = ?
      LIMIT 1
    ''', [path]);

    return rows.isNotEmpty;
  }

  Future<void> setFavorite(String path, bool favorite) async {
    if (favorite) {
      final trackId = await TrackIds.getOrCreate(_database, path);

      await _database.insert(
        'favorites',
        {'track_id': trackId},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    } else {
      await _database.rawDelete('''
        DELETE FROM favorites
        WHERE track_id IN (SELECT id FROM tracks WHERE path = ?)
      ''', [path]);
    }
  }
}