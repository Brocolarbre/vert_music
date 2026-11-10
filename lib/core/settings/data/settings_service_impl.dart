import 'package:music_player/core/settings/data/settings_data_source.dart';
import 'package:music_player/core/settings/domain/settings.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';

class SettingsServiceImpl implements SettingsService {
  final String path;

  final SettingsDataSource _dataSource = SettingsDataSource();

  Settings _settings = Settings.defaultValues();
  bool _isLoaded = false;

  SettingsServiceImpl({required this.path});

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