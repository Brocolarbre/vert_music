import 'dart:convert';

import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/utils/file_utils.dart';

class TrackTagsDataSource {
  Future<Map<String, TrackTag>> loadTags(String path) async {
    try {
      String fileContent = await FileUtils.readFileString(path);
      Map<String, dynamic> json = jsonDecode(fileContent.isNotEmpty ? fileContent : '{}');
      return json.map((key, value) => MapEntry(key, TrackTag(name: key, color: value['color'])));
    } catch (error) {
      return {};
    }
  }

  Future<Map<String, List<String>>> loadTrackTags(String path) async {
    try {
      String fileContent = await FileUtils.readFileString(path);
      Map<String, dynamic> json = jsonDecode(fileContent.isNotEmpty ? fileContent : '{}');
      return json.map((key, value) => MapEntry(key, List<String>.from(value)));
    } catch (error) {
      return {};
    }
  }

  Future<bool> saveTags(String path, List<TrackTag> tags) async {
    final json = { for (final tag in tags) tag.name: { 'color': tag.color, } };
    return FileUtils.writeFileString(path, jsonEncode(json));
  }

  Future<bool> saveTracksTags(String path, Map<String, List<String>> tracksTags) async {
    return FileUtils.writeFileString(path, jsonEncode(tracksTags));
  }
}