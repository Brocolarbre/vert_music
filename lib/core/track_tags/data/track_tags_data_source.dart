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

  Future<Map<String, List<String>>> loadTracksTags(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return {};

    Map<String, dynamic> json = jsonDecode(file);
    return json.map((key, value) => MapEntry(key, List<String>.from(value)));
  }

  Future<void> saveTags(String path, List<TrackTag> tags) async {
    final json = { for (final tag in tags) tag.name: { 'color': tag.color, } };
    FileUtils.writeFileAsString(path, jsonEncode(json));
  }

  Future<void> saveTracksTags(String path, Map<String, List<String>> tracksTags) async {
    FileUtils.writeFileAsString(path, jsonEncode(tracksTags));
  }
}