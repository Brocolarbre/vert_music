import 'dart:convert';

import 'package:music_player/core/utils/file_reader.dart';
import 'package:music_player/core/utils/file_writer.dart';
import 'package:music_player/features/dynamic_playlists/data/dynamic_playlist_mapper.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist.dart';

class DynamicPlaylistDataSource {
  Future<Set<DynamicPlaylist>> load(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => DynamicPlaylistMapper.fromJson(item as Map<String, dynamic>)).toSet();
  }

  Future<void> save(String path, Set<DynamicPlaylist> dynamicPlaylists) async {
    final json = dynamicPlaylists.map((dynamicPlaylist) => DynamicPlaylistMapper.toJson(dynamicPlaylist)).toList();
    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}