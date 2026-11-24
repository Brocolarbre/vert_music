import 'dart:convert';

import 'package:vert_music/core/utils/file_reader.dart';
import 'package:vert_music/core/utils/file_writer.dart';
import 'package:vert_music/features/playlists/data/playlist_mapper.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';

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