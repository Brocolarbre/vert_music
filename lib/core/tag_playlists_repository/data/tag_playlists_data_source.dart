import 'dart:convert';

import 'package:music_player/core/tag_playlists_repository/data/tag_playlist_mapper.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';
import 'package:music_player/utils/file_utils.dart';

class TagPlaylistsDataSource {
  Future<List<TagPlaylist>> load(String path) async {
    try {
      String file = await FileUtils.readFileString(path);
      if (file.isEmpty) return [];

      final List<dynamic> json = jsonDecode(file);
      return json.map((item) => TagPlaylistMapper.fromJson(item as Map<String, dynamic>)).toList();
    } catch (error) {
      return [];
    }
  }

  Future<bool> save(String path, List<TagPlaylist> tagPlaylists) async {
    final json = tagPlaylists.map((tagPlaylist) => TagPlaylistMapper.toJson(tagPlaylist)).toList();
    return FileUtils.writeFileString(path, jsonEncode(json));
  }
}