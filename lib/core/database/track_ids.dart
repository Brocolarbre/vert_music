import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/database/id_generator.dart';

abstract final class TrackIds {
  static Future<String> getOrCreate(DatabaseExecutor database, String path) async {
    await database.insert(
      'tracks',
      {'id': IdGenerator.generate(), 'path': path},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    final rows = await database.query(
      'tracks',
      columns: ['id'],
      where: 'path = ?',
      whereArgs: [path],
      limit: 1,
    );

    return rows.first['id'] as String;
  }

  static void insertIfAbsent(Batch batch, String path) {
    batch.insert(
      'tracks',
      {'id': IdGenerator.generate(), 'path': path},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}