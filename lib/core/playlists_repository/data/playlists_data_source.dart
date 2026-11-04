import 'dart:convert';

import 'package:music_player/core/playlists_repository/data/playlist_mapper.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/utils/storage/file_utils.dart';

class PlaylistsDataSource {
  Future<Set<Playlist>> load(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => PlaylistMapper.fromJson(item as Map<String, dynamic>)).toSet();
  }

  Future<void> save(String path, Set<Playlist> playlists) async {
    final json = playlists.map((playlist) => PlaylistMapper.toJson(playlist)).toList();
    await FileUtils.writeFileAsString(path, jsonEncode(json));
  }
}