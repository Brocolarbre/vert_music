import 'dart:convert';

import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/utils/storage/file_utils.dart';

class TrackTagsDataSource {
  Future<Map<String, TrackTag>> loadTags(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return {};

    Map<String, dynamic> json = jsonDecode(file);
    return json.map((key, value) => MapEntry(key, TrackTag(name: key, color: value['color'])));
  }

  Future<Map<String, Set<String>>> loadTracksTags(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return {};

    Map<String, dynamic> json = jsonDecode(file);
    return json.map((key, value) => MapEntry(key, Set<String>.from(value)));
  }

  Future<void> saveTags(String path, Set<TrackTag> tags) async {
    final json = { for (final tag in tags) tag.name: { 'color': tag.color, } };
    await FileUtils.writeFileAsString(path, jsonEncode(json));
  }

  Future<void> saveTracksTags(String path, Map<String, Set<String>> tracksTags) async {
    final json = tracksTags.map((key, value) => MapEntry(key, value.toList()));
    await FileUtils.writeFileAsString(path, jsonEncode(json));
  }
}