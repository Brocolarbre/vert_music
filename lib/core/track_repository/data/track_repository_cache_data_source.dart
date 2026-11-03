import 'dart:convert';
import 'dart:io';

import 'package:music_player/core/track_repository/data/track_directory_mapper.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:path_provider/path_provider.dart';

class TrackRepositoryCacheDataSource {
  Future<Map<String, TrackDirectory>> load() async {
    try {
      final file = await _getCacheFile();
      if (!await file.exists()) return {};

      final json = await file.readAsString();
      if (json.isEmpty) return {};

      final decoded = jsonDecode(json) as Map<String, dynamic>;

      return {
        for (final entry in decoded.entries)
          entry.key: TrackDirectoryMapper.fromJson(Map<String, dynamic>.from(entry.value as Map)),
      };
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, TrackDirectory> directories) async {
    final file = await _getCacheFile();
    final json = <String, dynamic>{
      for (final entry in directories.entries)
        entry.key: TrackDirectoryMapper.toJson(entry.value),
    };

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(jsonEncode(json), flush: true);
    await temporaryFile.rename(file.path);
  }

  Future<File> _getCacheFile() async {
    final directory = await getApplicationSupportDirectory();
    final cacheDirectory = Directory('${directory.path}/cache');

    await cacheDirectory.create(recursive: true);
    return File('${cacheDirectory.path}/track_repository.json');
  }
}