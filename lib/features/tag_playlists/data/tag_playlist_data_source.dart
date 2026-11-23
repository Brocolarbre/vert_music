import 'dart:convert';

import 'package:music_player/core/utils/file_reader.dart';
import 'package:music_player/core/utils/file_writer.dart';
import 'package:music_player/features/tag_playlists/data/tag_playlist_mapper.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';

class TagPlaylistDataSource {
  Future<Set<TagPlaylist>> load(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => TagPlaylistMapper.fromJson(item as Map<String, dynamic>)).toSet();
  }

  Future<void> save(String path, Set<TagPlaylist> tagPlaylists) async {
    final json = tagPlaylists.map((tagPlaylist) => TagPlaylistMapper.toJson(tagPlaylist)).toList();
    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}