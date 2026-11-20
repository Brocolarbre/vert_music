import 'dart:convert';
import 'dart:io';

import 'package:music_player/features/library/library/data/library_directory_mapper.dart';
import 'package:music_player/features/library/library/domain/library_directory.dart';

class LibraryRepositoryCacheDataSource {
  Future<Map<String, LibraryDirectory>> load(String path) async {
    final file = File(path);
    if (!await file.exists()) return {};

    final json = await file.readAsString();
    if (json.isEmpty) return {};

    final decoded = jsonDecode(json) as Map<String, dynamic>;

    return {
      for (final entry in decoded.entries)
        entry.key: LibraryDirectoryMapper.fromJson(Map<String, dynamic>.from(entry.value as Map)),
    };
  }

  Future<void> save(String path, Map<String, LibraryDirectory> directories) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final json = <String, dynamic>{
      for (final entry in directories.entries)
        entry.key: LibraryDirectoryMapper.toJson(entry.value),
    };

    final temporaryFile = File('${file.path}.tmp');
    await temporaryFile.writeAsString(jsonEncode(json), flush: true);
    await temporaryFile.rename(file.path);
  }
}