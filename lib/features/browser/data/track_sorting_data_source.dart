import 'package:sqflite/sqflite.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';

class TrackSortingDataSource {
  final Database _database;

  const TrackSortingDataSource(this._database);

  Future<TrackSorting?> getScreenSorting(String screen) async {
    final rows = await _database.query(
      'screen_sorting',
      columns: ['sort_mode'],
      where: 'screen = ?',
      whereArgs: [screen],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return _parse(rows.single['sort_mode'] as String);
  }

  Future<void> setScreenSorting(String screen, TrackSorting sorting) async {
    await _database.insert(
      'screen_sorting',
      {'screen': screen, 'sort_mode': sorting.name},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<TrackSorting?> getPlaylistSorting(String playlist) async {
    final rows = await _database.query(
      'playlists',
      columns: ['sort_mode'],
      where: 'name = ?',
      whereArgs: [playlist],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return _parse(rows.single['sort_mode'] as String);
  }

  Future<void> setPlaylistSorting(String playlist, TrackSorting sorting) async {
    await _database.update(
      'playlists',
      {'sort_mode': sorting.name},
      where: 'name = ?',
      whereArgs: [playlist],
    );
  }

  TrackSorting? _parse(String value) => TrackSorting.values.asNameMap()[value];
}