import 'package:sqflite/sqflite.dart';
import 'package:vert_music/core/database/id_generator.dart';
import 'package:vert_music/core/database/track_ids.dart';
import 'package:vert_music/features/tags/domain/tag.dart';

class TagDataSource {
  static const String _linkSql = '''
    INSERT OR IGNORE INTO track_tags (track_id, tag_id)
    SELECT t.id, g.id
    FROM tracks t, tags g
    WHERE t.path = ? AND g.name = ?
  ''';
  
  final Database _database;

  const TagDataSource(this._database);

  Future<Set<Tag>> getTags() async {
    final rows = await _database.rawQuery('SELECT name, color FROM tags ORDER BY rowid');
    return rows.map(_toTag).toSet();
  }

  Future<Set<Tag>> getTrackTags(String trackPath) async {
    final rows = await _database.rawQuery('''
      SELECT g.name, g.color
      FROM track_tags tt
      JOIN tracks t ON t.id = tt.track_id
      JOIN tags g ON g.id = tt.tag_id
      WHERE path = ?
      ORDER BY g.rowid
    ''', [trackPath]);

    return rows.map(_toTag).toSet();
  }

  Future<Map<String, Set<Tag>>> getTracksTags() async {
    final rows = await _database.rawQuery('''
      SELECT t.path, g.name, g.color
      FROM track_tags tt
      JOIN tracks t ON t.id = tt.track_id
      JOIN tags g ON g.id = tt.tag_id
      WHERE missing_since IS NULL
      ORDER BY g.rowid
    ''');

    final result = <String, Set<Tag>>{};

    for (final row in rows) {
      result.putIfAbsent(row['path'] as String, () => {}).add(_toTag(row));
    }

    return result;
  }

  Future<Set<String>> getTagTracks(String tagName) async {
    final rows = await _database.rawQuery('''
      SELECT t.path
      FROM track_tags tt
      JOIN tracks t ON t.id = tt.track_id
      JOIN tags g ON g.id = tt.tag_id
      WHERE g.name = ? AND t.missing_since IS NULL
    ''', [tagName]);

    return rows.map((row) => row['path'] as String).toSet();
  }

  Future<void> createTag(Tag tag) async {
    await _database.transaction((transaction) async {
      final updated = await transaction.update(
        'tags',
        {'color': tag.color},
        where: 'name = ?',
        whereArgs: [tag.name],
      );

      if (updated == 0) {
        transaction.insert('tags', {
          'id': IdGenerator.generate(),
          'name': tag.name,
          'color': tag.color,
        });
      }
    });
  }

  Future<void> removeTags(Set<String> names) async {
    if (names.isEmpty) return;

    final batch = _database.batch();

    for (final name in names) {
      batch.delete('tags', where: 'name = ?', whereArgs: [name]);
    }

    await batch.commit(noResult: true);
  }

  Future<void> editTag(String oldName, Tag newTag) async {
    await _database.transaction((transaction) async {
      if (oldName != newTag.name) {
        final taken = await transaction.query(
          'tags',
          columns: ['id'],
          where: 'name = ?',
          whereArgs: [newTag.name],
          limit: 1,
        );

        if (taken.isNotEmpty) {
          throw ArgumentError('A tag with this name already exists.');
        }
      }

      await transaction.update(
        'tags',
        {'name': newTag.name, 'color': newTag.color},
        where: 'name = ?',
        whereArgs: [oldName],
      );
    });
  }

  Future<void> addTagsToTracks(Set<String> tagNames, Set<String> trackPaths) async {
    if (tagNames.isEmpty || trackPaths.isEmpty) return;

    final batch = _database.batch();

    for (final path in trackPaths) {
      TrackIds.insertIfAbsent(batch, path);

      for (final name in tagNames) {
        batch.rawInsert(_linkSql, [path, name]);
      }
    }

    await batch.commit(noResult: true);
  }

  Future<void> removeTagsFromTrack(String trackPath, Set<String> tagNames) async {
    if (tagNames.isEmpty) return;

    final batch = _database.batch();

    for (final name in tagNames) {
      batch.rawDelete('''
        DELETE FROM track_tags
        WHERE track_id = (SELECT id FROM tracks WHERE path = ?)
        AND tag_id = (SELECT id from tags WHERE name = ?)
      ''', [trackPath, name]);
    }

    await batch.commit(noResult: true);
  }

  Future<void> setTagTracks(String tagName, Set<String> trackPaths) async {
    final batch = _database.batch();

    batch.rawDelete('''
      DELETE FROM track_tags
      WHERE tag_id = (SELECT id FROM tags WHERE name = ?)
      AND track_id IN (SELECT id FROM tracks WHERE missing_since IS NULL)
    ''', [tagName]);

    for (final path in trackPaths) {
      TrackIds.insertIfAbsent(batch, path);
      batch.rawInsert(_linkSql, [path, tagName]);
    }

    await batch.commit(noResult: true);
  }

  static Tag _toTag(Map<String, Object?> row) => Tag(name: row['name'] as String, color: row['color'] as String);
}