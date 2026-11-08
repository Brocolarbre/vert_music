import 'package:music_player/core/settings/domain/settings.dart';

class SettingsMapper {
  static Map<String, dynamic> toJson(Settings settings) => {
    'load_batch_size': settings.loadBatchSize,
  };

  static Settings fromJson(Map<String, dynamic> json) => Settings(
    loadBatchSize: json['load_batch_size'] as int,
  );
}