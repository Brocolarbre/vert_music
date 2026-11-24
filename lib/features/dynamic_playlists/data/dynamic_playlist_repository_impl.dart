import 'package:music_player/features/dynamic_playlists/data/dynamic_playlist_data_source.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';

class DynamicPlaylistRepositoryImpl implements DynamicPlaylistRepository {
  final String path;
  final DynamicPlaylistDataSource _dataSource = DynamicPlaylistDataSource();

  Set<DynamicPlaylist> _dynamicPlaylists = {};
  bool _isLoaded = false;

  DynamicPlaylistRepositoryImpl({required this.path});

  @override
  Future<Set<DynamicPlaylist>> getDynamicPlaylists() async {
    await _load();
    return Set.unmodifiable(_dynamicPlaylists);
  }

  @override
  Future<void> createDynamicPlaylist(DynamicPlaylist dynamicPlaylist) async {
    await _load();
    _dynamicPlaylists.add(dynamicPlaylist);
    await _save();
  }

  @override
  Future<void> removeDynamicPlaylist(String dynamicPlaylist) async {
    await _load();
    _dynamicPlaylists.removeWhere((item) => item.name == dynamicPlaylist);
    await _save();
  }

  @override
  Future<void> editDynamicPlaylist(String dynamicPlaylist, DynamicPlaylist newDynamicPlaylist) async {
    await _load();

    final oldDynamicPlaylist = _dynamicPlaylists.firstWhere((item) => item.name == dynamicPlaylist);
    
    _dynamicPlaylists.remove(oldDynamicPlaylist);
    _dynamicPlaylists.add(newDynamicPlaylist);

    await _save();
  }

  Future<void> _load() async {
    if (_isLoaded) return;

    _dynamicPlaylists = await _dataSource.load(path);
    _isLoaded = true;
  }

  Future<void> _save() async {
    await _dataSource.save(path, _dynamicPlaylists);
  }
}