import 'package:music_player/features/settings/data/settings_data_source.dart';
import 'package:music_player/features/settings/domain/settings.dart';
import 'package:music_player/features/settings/domain/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final String path;

  final SettingsDataSource _dataSource = SettingsDataSource();

  Settings _settings = Settings.defaultValues();
  bool _isLoaded = false;

  SettingsRepositoryImpl({required this.path});

  @override
  Future<Settings> getSettings() async {
    await _load();
    return _settings;
  }

  @override
  Future<void> setSettings(Settings settings) async {
    _settings = settings;
    await _save();
  }

  Future<void> _load() async {
    if (_isLoaded) return;

    _settings = await _dataSource.load(path);
    _isLoaded = true;
  }

  Future<void> _save() async {
    await _dataSource.save(path, _settings);
  }
}