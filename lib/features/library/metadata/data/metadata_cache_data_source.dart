import 'dart:convert';
import 'dart:io';

import 'package:music_player/core/utils/file_writer.dart';
import 'package:music_player/features/library/metadata/data/metadata_mapper.dart';
import 'package:music_player/features/library/metadata/domain/metadata.dart';

class MetadataCacheDataSource {
  Future<Map<String, Metadata>> load(String path) async {
    final file = File(path);
    if (!await file.exists()) return {};

    final json = await file.readAsString();
    if (json.isEmpty) return {};

    final decoded = jsonDecode(json) as Map<String, dynamic>;
    final result = <String, Metadata>{};

    for (final entry in decoded.entries) {
      result[entry.key] = MetadataMapper.fromJson(Map<String, dynamic>.from(entry.value as Map));
    }

    return result;
  }

  Future<void> save(String path, Map<String, Metadata> metadata) async {
    final json = <String, dynamic>{
      for (final entry in metadata.entries)
        entry.key: MetadataMapper.toJson(entry.value),
    };

    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}