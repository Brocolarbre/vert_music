import 'dart:convert';

import 'package:vert_music/core/utils/file_reader.dart';
import 'package:vert_music/core/utils/file_writer.dart';
import 'package:vert_music/features/settings/data/settings_mapper.dart';
import 'package:vert_music/features/settings/domain/settings.dart';

class SettingsDataSource {
  Future<Settings> load(String path) async {
    String file = await FileReader.readAsString(path);
    if (file.isEmpty) return Settings.defaultValues();

    final Map<String, dynamic> json = jsonDecode(file);
    return SettingsMapper.fromJson(json);
  }

  Future<void> save(String path, Settings settings) async {
    final json = SettingsMapper.toJson(settings);
    await FileWriter.writeAsString(path, jsonEncode(json));
  }
}