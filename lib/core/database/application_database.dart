import 'package:sqflite/sqflite.dart';

abstract final class ApplicationDatabase {
  static const int _version = 5;

  static Future<Database> open(String path) {
    return openDatabase(
      path,
      version: _version,
      onConfigure: (database) => database.execute('PRAGMA foreign_keys = ON'),
      onCreate: (database, version) => _migrate(database, 0, version),
      onUpgrade: _migrate,
    );
  }

  static Future<void> _migrate(Database database, int oldVersion, int newVersion) async {
    if (oldVersion < 1) await _createVersion1(database);
    if (oldVersion < 2) await _createVersion2(database);
    if (oldVersion < 3) await _createVersion3(database);
    if (oldVersion < 4) await _createVersion4(database);
    if (oldVersion < 5) await _createVersion5(database);
  }

  static Future<void> _createVersion1(Database database) async {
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

  static Future<void> _createVersion2(Database database) async {
    await database.execute('''
      CREATE TABLE metadata (
        track_id TEXT PRIMARY KEY REFERENCES tracks(id) ON DELETE CASCADE,
        title TEXT NOT NULL,
        artist TEXT,
        duration INTEGER NOT NULL,
        image_path TEXT
      )
    ''');
  }

  static Future<void> _createVersion3(Database database) async {
    await database.execute("ALTER TABLE playlists ADD COLUMN sort_mode TEXT NOT NULL DEFAULT 'custom'");

    await database.execute('''
      CREATE TABLE screen_sorting (
        screen TEXT PRIMARY KEY,
        sort_mode TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _createVersion4(Database database) async {
    await database.execute('''
      CREATE TABLE directories (
        id TEXT PRIMARY KEY,
        path TEXT NOT NULL UNIQUE,
        parent_id TEXT REFERENCES directories(id) ON DELETE CASCADE
      )
    ''');

    await database.execute('ALTER TABLE tracks ADD COLUMN directory_id TEXT REFERENCES directories(id) ON DELETE SET NULL');
    await database.execute('ALTER TABLE tracks ADD COLUMN size INTEGER');
    await database.execute('ALTER TABLE tracks ADD COLUMN modified_at INTEGER');
    await database.execute('ALTER TABLE tracks ADD COLUMN missing_since INTEGER');

    await database.execute('CREATE INDEX idx_directories_parent ON directories(parent_id)');
    await database.execute('CREATE INDEX idx_tracks_directory ON tracks(directory_id)');
  }

  static Future<void> _createVersion5(Database database) async {
    await database.execute('CREATE INDEX idx_playlist_tracks_track ON playlist_tracks(track_id)');
    await database.execute('CREATE INDEX idx_dynamic_playlist_tags_tag ON dynamic_playlist_tags(tag_id)');
  }
}