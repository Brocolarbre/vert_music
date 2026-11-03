import 'dart:convert';
import 'dart:io';

import 'package:music_player/core/track_metadata/data/track_metadata_mapper.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';
import 'package:path_provider/path_provider.dart';

class TrackMetadataCacheDataSource {
  Future<Map<String, TrackMetadata>> load() async {
    try {
      final file = await _getCacheFile();
      if (!await file.exists()) return {};

      final json = await file.readAsString();
      if (json.isEmpty) return {};

      final decoded = jsonDecode(json) as Map<String, dynamic>;
      final result = <String, TrackMetadata>{};

      for (final entry in decoded.entries) {
        try {
          result[entry.key] = TrackMetadataMapper.fromJson(Map<String, dynamic>.from(entry.value as Map));
        } catch (_) {

        }
      }

      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<String, TrackMetadata> metadata) async {
    final file = await _getCacheFile();
    final json = <String, dynamic>{
      for (final entry in metadata.entries)
        entry.key: TrackMetadataMapper.toJson(entry.value),
    };

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(jsonEncode(json), flush: true);
    await temporaryFile.rename(file.path);
  }

  Future<File> _getCacheFile() async {
    final directory = await getApplicationSupportDirectory();
    final cacheDirectory = Directory('${directory.path}/cache');

    await cacheDirectory.create(recursive: true);
    return File('${cacheDirectory.path}/track_metadata.json');
  }
}