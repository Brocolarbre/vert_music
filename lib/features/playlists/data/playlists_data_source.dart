import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/database/id_generator.dart';
import 'package:vert_music/core/database/track_ids.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';

class PlaylistsDataSource {
  final Database _database;

  const PlaylistsDataSource(this._database);

  Future<Set<Playlist>> getPlaylists() async {
    final rows = await _database.rawQuery('''
      SELECT p.name, p.color, t.path
      FROM playlists p
      LEFT JOIN playlist_tracks pt ON pt.playlist_id = p.id
      LEFT JOIN tracks t ON t.id = pt.track_id AND t.missing_since IS NULL
      ORDER BY p.rowid, pt.position
    ''');

    final colors = <String, String>{};
    final tracks = <String, Set<String>>{};

    for (final row in rows) {
      final name = row['name'] as String;
      colors[name] = row['color'] as String;

      final playlistTracks = tracks.putIfAbsent(name, () => <String>{});

      final path = row['path'] as String?;
      if (path != null) playlistTracks.add(path);
    }

    return {
      for (final name in colors.keys)
        Playlist(name: name, color: colors[name]!, tracks: tracks[name]!),
    };
  }

  Future<void> createPlaylist(Playlist playlist) async {
    await _database.transaction((transaction) async {
      final playlistId = IdGenerator.generate();

      await transaction.insert('playlists', {
        'id': playlistId,
        'name': playlist.name,
        'color': playlist.color,
      });

      await _insertTracks(transaction, playlistId, playlist.tracks);
    });
  }

  Future<void> removePlaylists(Set<String> names) async {
    if (names.isEmpty) return;

    final batch = _database.batch();

    for (final name in names) {
      batch.delete('playlists', where: 'name = ?', whereArgs: [name]);
    }

    await batch.commit(noResult: true);
  }

  Future<void> editPlaylist(String oldName, Playlist newPlaylist) async {
    await _database.transaction((transaction) async {
      final playlistId = await _getPlaylistId(transaction, oldName);

      await transaction.update(
        'playlists',
        {'name': newPlaylist.name, 'color': newPlaylist.color},
        where: 'id = ?',
        whereArgs: [playlistId],
      );

      await transaction.rawDelete('''
        DELETE FROM playlist_tracks
        WHERE playlist_id = ?
        AND track_id IN (SELECT id FROM tracks WHERE missing_since IS NULL)
      ''', [playlistId]);

      await _insertTracks(transaction, playlistId, newPlaylist.tracks);
    });
  }

  Future<void> addTrackToPlaylist(String trackPath, String playlistName) async {
    await _database.transaction((transaction) async {
      final playlistId = await _getPlaylistId(transaction, playlistName);
      final trackId = await TrackIds.getOrCreate(transaction, trackPath);

      await transaction.rawInsert('''
        INSERT OR IGNORE INTO playlist_tracks (playlist_id, track_id, position)
        SELECT ?, ?, COALESCE(MAX(position), -1) + 1
        FROM playlist_tracks
        WHERE playlist_id = ?
      ''', [playlistId, trackId, playlistId]);
    });
  }

  Future<void> removeTrackFromPlaylist(String trackPath, String playlistName) async {
    await _database.rawDelete('''
      DELETE FROM playlist_tracks
      WHERE playlist_id = (SELECT id FROM playlists WHERE name = ?)
      AND track_id = (SELECT id FROM tracks WHERE path = ?)
    ''', [playlistName, trackPath]);
  }

  Future<void> setPlaylistOrder(String playlistName, List<String> orderedPaths) async {
    final batch = _database.batch();

    for (var position = 0; position < orderedPaths.length; position++) {
      batch.rawUpdate('''
        UPDATE playlist_tracks
        SET position = ?
        WHERE playlist_id = (SELECT id FROM playlists WHERE name = ?)
        AND track_id = (SELECT id from tracks WHERE path = ?)
      ''', [position, playlistName, orderedPaths[position]]);
    }

    await batch.commit(noResult: true);
  }

  Future<String> _getPlaylistId(DatabaseExecutor database, String name) async {
    final rows = await database.query(
      'playlists',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );

    if (rows.isEmpty) throw StateError('Playlist not found: $name');

    return rows.first['id'] as String;
  }

  Future<void> _insertTracks(Transaction transaction, String playlistId, Set<String> paths) async {
    final batch = transaction.batch();
    var position = 0;

    for (final path in paths) {
      TrackIds.insertIfAbsent(batch, path);
      batch.rawInsert('''
        INSERT INTO playlist_tracks (playlist_id, track_id, position)
        SELECT ?, id, ? FROM tracks WHERE path = ?
      ''', [playlistId, position++, path]);
    }

    await batch.commit(noResult: true);
  }
}