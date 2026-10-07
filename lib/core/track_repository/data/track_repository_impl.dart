import 'package:music_player/core/track_repository/data/track_repository_data_source.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/utils/cache.dart';
import 'package:music_player/utils/permission_utils.dart';
import 'package:permission_handler/permission_handler.dart';

class TrackRepositoryImpl implements TrackRepository {
  final TrackRepositoryDataSource _dataSource = TrackRepositoryDataSource();
  final Cache<String, List<String>> _trackCache = Cache();
  final Cache<String, TrackDirectory> _directoryCache = Cache();

  @override
  Future<List<String>> getTracks(String path) async {
    if (_trackCache.contains(path)) {
      return _trackCache.get(path)!;
    }

    if (!await PermissionUtils.requestPermission(Permission.audio)) {
      throw Exception('No audio permission');
    }

    final tracks = await _dataSource.findTracks(path);
    _trackCache.set(path, tracks);

    return tracks;
  }

  @override
  Future<TrackDirectory> getDirectories(String path) async {
    if (_directoryCache.contains(path)) {
      return _directoryCache.get(path)!;
    }

    if (!await PermissionUtils.requestPermission(Permission.audio)) {
      throw Exception('No audio permission');
    }

    final directories = await _dataSource.findDirectories(path);
    _directoryCache.set(path, directories);

    return directories;
  }
}