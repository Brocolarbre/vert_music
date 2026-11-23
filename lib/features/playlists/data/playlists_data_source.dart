import 'dart:convert';

import 'package:music_player/core/utils/file_reader.dart';
import 'package:music_player/core/utils/file_writer.dart';
import 'package:music_player/features/playlists/data/playlist_mapper.dart';
import 'package:music_player/features/playlists/domain/playlist.dart';

class PlaylistsDataSource {
  Future<Set<Playlist>> load(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => PlaylistMapper.fromJson(item as Map<String, dynamic>)).toSet();
  }

  Future<void> save(String path, Set<Playlist> playlists) async {
    final json = playlists.map((playlist) => PlaylistMapper.toJson(playlist)).toList();
    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}