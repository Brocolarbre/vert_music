import 'dart:convert';

import 'package:music_player/core/tag_playlists_repository/data/tag_playlist_mapper.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';
import 'package:music_player/utils/storage/file_utils.dart';

class TagPlaylistsDataSource {
  Future<Set<TagPlaylist>> load(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => TagPlaylistMapper.fromJson(item as Map<String, dynamic>)).toSet();
  }

  Future<void> save(String path, Set<TagPlaylist> tagPlaylists) async {
    final json = tagPlaylists.map((tagPlaylist) => TagPlaylistMapper.toJson(tagPlaylist)).toList();
    await FileUtils.writeFileAsString(path, jsonEncode(json));
  }
}