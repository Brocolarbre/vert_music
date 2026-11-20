import 'dart:convert';

import 'package:music_player/features/settings/data/settings_mapper.dart';
import 'package:music_player/features/settings/domain/settings.dart';
import 'package:music_player/core/utils/file.dart';

class SettingsDataSource {
  Future<Settings> load(String path) async {
    String file = await FileUtils.readFileAsString(path);
    if (file.isEmpty) return Settings.defaultValues();

    final Map<String, dynamic> json = jsonDecode(file);
    return SettingsMapper.fromJson(json);
  }

  Future<void> save(String path, Settings settings) async {
    final json = SettingsMapper.toJson(settings);
    await FileUtils.writeFileAsString(path, jsonEncode(json));
  }
}