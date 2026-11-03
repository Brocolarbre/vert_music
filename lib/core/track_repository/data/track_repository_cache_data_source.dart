import 'dart:convert';
import 'dart:io';

import 'package:music_player/core/track_repository/data/track_directory_mapper.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';

class TrackRepositoryCacheDataSource {
  Future<Map<String, TrackDirectory>> load(String path) async {
    final file = File(path);
    if (!await file.exists()) return {};

    final json = await file.readAsString();
    if (json.isEmpty) return {};

    final decoded = jsonDecode(json) as Map<String, dynamic>;

    return {
      for (final entry in decoded.entries)
        entry.key: TrackDirectoryMapper.fromJson(Map<String, dynamic>.from(entry.value as Map)),
    };
  }

  Future<void> save(String path, Map<String, TrackDirectory> directories) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final json = <String, dynamic>{
      for (final entry in directories.entries)
        entry.key: TrackDirectoryMapper.toJson(entry.value),
    };

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(jsonEncode(json), flush: true);
    await temporaryFile.rename(file.path);
  }
}