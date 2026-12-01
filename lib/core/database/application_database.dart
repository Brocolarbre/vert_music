import 'package:sqflite/sqflite.dart';

abstract final class ApplicationDatabase {
  static const int _version = 1;

  static Future<Database> open(String path) {
    return openDatabase(
      path,
      version: _version,
      onConfigure: (database) => database.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database database, int version) async {
    await database.execute('''
      CREATE TABLE tracks (
        id TEXT PRIMARY KEY,
        path TEXT NOT NULL UNIQUE
      )
    ''');

    await database.execute('''
      CREATE TABLE favorites (
        track_id TEXT PRIMARY KEY REFERENCES tracks(id) ON DELETE CASCADE
      )
    ''');

    await database.execute('''
      CREATE TABLE tags (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        color TEXT NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE track_tags (
        track_id TEXT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
        tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
        PRIMARY KEY (track_id, tag_id)
      )
    ''');

    await database.execute('CREATE INDEX idx_track_tags_tag ON track_tags(tag_id)');

    await database.execute('''
      CREATE TABLE playlists (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        color TEXT NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE playlist_tracks (
        playlist_id TEXT NOT NULL REFERENCES playlists(id) ON DELETE CASCADE,
        track_id TEXT NOT NULL REFERENCES tracks(id) ON DELETE CASCADE,
        position INTEGER NOT NULL,
        PRIMARY KEY (playlist_id, track_id)
      )
    ''');

    await database.execute('''
      CREATE TABLE dynamic_playlists (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        color TEXT NOT NULL,
        match_mode TEXT NOT NULL
      )
    ''');

    await database.execute('''
      CREATE TABLE dynamic_playlist_tags (
        dynamic_playlist_id TEXT NOT NULL REFERENCES dynamic_playlists(id) ON DELETE CASCADE,
        tag_id TEXT NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
        PRIMARY KEY (dynamic_playlist_id, tag_id)
      )
    ''');
  }
}