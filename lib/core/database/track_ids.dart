import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

abstract final class TrackIds {
  static const Uuid _uuid = Uuid();

  static Future<String> getOrCreate(DatabaseExecutor database, String path) async {
    await database.insert(
      'tracks',
      {'id': _uuid.v4(), 'path': path},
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
      {'id': _uuid.v4(), 'path': path},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }
}