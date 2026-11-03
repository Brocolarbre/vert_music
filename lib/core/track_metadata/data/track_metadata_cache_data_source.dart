import 'dart:convert';
import 'dart:io';

import 'package:music_player/core/track_metadata/data/track_metadata_mapper.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata.dart';

class TrackMetadataCacheDataSource {
  Future<Map<String, TrackMetadata>> load(String path) async {
    final file = File(path);
    if (!await file.exists()) return {};

    final json = await file.readAsString();
    if (json.isEmpty) return {};

    final decoded = jsonDecode(json) as Map<String, dynamic>;
    final result = <String, TrackMetadata>{};

    for (final entry in decoded.entries) {
      result[entry.key] = TrackMetadataMapper.fromJson(Map<String, dynamic>.from(entry.value as Map));
    }

    return result;
  }

  Future<void> save(String path, Map<String, TrackMetadata> metadata) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final json = <String, dynamic>{
      for (final entry in metadata.entries)
        entry.key: TrackMetadataMapper.toJson(entry.value),
    };

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(jsonEncode(json), flush: true);
    await temporaryFile.rename(file.path);
  }
}