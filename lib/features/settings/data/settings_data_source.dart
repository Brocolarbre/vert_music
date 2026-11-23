import 'dart:convert';

import 'package:music_player/core/utils/file_reader.dart';
import 'package:music_player/core/utils/file_writer.dart';
import 'package:music_player/features/settings/data/settings_mapper.dart';
import 'package:music_player/features/settings/domain/settings.dart';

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