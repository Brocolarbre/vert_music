import 'dart:convert';

import 'package:music_player/core/utils/file_reader.dart';
import 'package:music_player/core/utils/file_writer.dart';
import 'package:music_player/features/tags/domain/tag.dart';

class TagDataSource {
  Future<Map<String, Tag>> loadTags(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return {};

    Map<String, dynamic> json = jsonDecode(file);
    return json.map((key, value) => MapEntry(key, Tag(name: key, color: value['color'])));
  }

  Future<Map<String, Set<String>>> loadTracksTags(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return {};

    Map<String, dynamic> json = jsonDecode(file);
    return json.map((key, value) => MapEntry(key, Set<String>.from(value)));
  }

  Future<void> saveTags(String path, Set<Tag> tags) async {
    final json = { for (final tag in tags) tag.name: { 'color': tag.color, } };
    await FileWriter.writeAsString(path, jsonEncode(json));
  }

  Future<void> saveTracksTags(String path, Map<String, Set<String>> tracksTags) async {
    final json = tracksTags.map((key, value) => MapEntry(key, value.toList()));
    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}