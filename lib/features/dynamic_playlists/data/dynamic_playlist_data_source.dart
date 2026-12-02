import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/database/id_generator.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:vert_music/features/dynamic_playlists/domain/tag_filter.dart';

class DynamicPlaylistDataSource {
  final Database _database;

  const DynamicPlaylistDataSource(this._database);

  Future<Set<DynamicPlaylist>> getDynamicPlaylists() async {
    final rows = await _database.rawQuery('''
      SELECT d.name, d.color, d.match_mode, g.name AS tag_name
      FROM dynamic_playlists d
      LEFT JOIN dynamic_playlist_tags dt ON dt.dynamic_playlist_id = d.id
      LEFT JOIN tags g ON g.id = dt.tag_id
      ORDER BY d.rowid, g.rowid
    ''');

    final colors = <String, String>{};
    final modes = <String, TagMatchMode>{};
    final tags = <String, Set<String>>{};

    for (final row in rows) {
      final name = row['name'] as String;
      colors[name] = row['color'] as String;
      modes[name] = TagMatchMode.values.byName(row['match_mode'] as String);

      final playlistTags = tags.putIfAbsent(name, () => <String>{});

      final tagName = row['tag_name'] as String?;
      if (tagName != null) playlistTags.add(tagName);
    }

    return {
      for (final name in colors.keys)
        DynamicPlaylist(name: name, color: colors[name]!, filter: TagFilter(tags: tags[name]!, mode: modes[name]!)),
    };
  }

  Future<void> createDynamicPlaylist(DynamicPlaylist dynamicPlaylist) async {
    await _database.transaction((transaction) async {
      final dynamicPlaylistId = IdGenerator.generate();

      await transaction.insert('dynamic_playlists', {
        'id': dynamicPlaylistId,
        'name': dynamicPlaylist.name,
        'color': dynamicPlaylist.color,
        'match_mode': dynamicPlaylist.filter.mode.name,
      });

      await _insertTags(transaction, dynamicPlaylistId, dynamicPlaylist.filter.tags);
    });
  }

  Future<void> removeDynamicPlaylist(String name) async {
    await _database.delete('dynamic_playlists', where: 'name = ?', whereArgs: [name]);
  }

  Future<void> editDynamicPlaylist(String oldName, DynamicPlaylist newDynamicPlaylist) async {
    await _database.transaction((transaction) async {
      final dynamicPlaylistId = await _getDynamicPlaylistId(transaction, oldName);

      await transaction.update(
        'dynamic_playlists',
        {'name': newDynamicPlaylist.name, 'color': newDynamicPlaylist.color, 'match_mode': newDynamicPlaylist.filter.mode.name},
        where: 'id = ?',
        whereArgs: [dynamicPlaylistId],
      );

      await transaction.delete(
        'dynamic_playlist_tags',
        where: 'dynamic_playlist_id = ?',
        whereArgs: [dynamicPlaylistId],
      );

      await _insertTags(transaction, dynamicPlaylistId, newDynamicPlaylist.filter.tags);
    });
  }

  Future<String> _getDynamicPlaylistId(DatabaseExecutor database, String name) async {
    final rows = await database.query(
      'dynamic_playlists',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [name],
      limit: 1,
    );

    if (rows.isEmpty) throw StateError('Dynamic playlist not found: $name');

    return rows.first['id'] as String;
  }

  Future<void> _insertTags(Transaction transaction, String dynamicPlaylistId, Set<String> tagNames) async {
    final batch = transaction.batch();

    for (final tagName in tagNames) {
      batch.rawInsert('''
        INSERT OR IGNORE INTO dynamic_playlist_tags (dynamic_playlist_id, tag_id)
        SELECT ?, id FROM tags WHERE name = ?
      ''', [dynamicPlaylistId, tagName]);
    }

    await batch.commit(noResult: true);
  }
}