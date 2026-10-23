import 'dart:convert';

import 'package:music_player/core/playlists_repository/data/playlist_mapper.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/utils/file_utils.dart';

class PlaylistsDataSource {
  Future<List<Playlist>> load(String path) async {
    try {
      String file = await FileUtils.readFileString(path);
      if (file.isEmpty) return [];

      final List<dynamic> json = jsonDecode(file);
      return json.map((item) => PlaylistMapper.fromJson(item as Map<String, dynamic>)).toList();
    } catch (error) {
      return [];
    }
  }

  Future<bool> save(String path, List<Playlist> playlists) async {
    final json = playlists.map((tagPlaylist) => PlaylistMapper.toJson(tagPlaylist)).toList();
    return FileUtils.writeFileString(path, jsonEncode(json));
  }
}