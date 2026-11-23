import 'dart:convert';

import 'package:music_player/core/utils/file_reader.dart';
import 'package:music_player/core/utils/file_writer.dart';

class FavoriteDataSource {
  Future<Set<String>> load(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return {};

    final List<dynamic> json = jsonDecode(file);
    return json.map((item) => item as String).toSet();
  }

  Future<void> save(String path, Set<String> favorites) async {
    final json = favorites.toList();
    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}