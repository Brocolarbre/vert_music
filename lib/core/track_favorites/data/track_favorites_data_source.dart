import 'dart:convert';

import 'package:music_player/utils/storage/file_utils.dart';

class TrackFavoritesDataSource {
  Future<Set<String>> load(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => item as String).toSet();
  }

  Future<void> save(String path, Set<String> favorites) async {
    final json = favorites.toList();
    await FileUtils.writeFileAsString(path, jsonEncode(json));
  }
}