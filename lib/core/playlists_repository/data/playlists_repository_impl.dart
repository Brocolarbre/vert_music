import 'package:music_player/core/playlists_repository/data/playlists_data_source.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';

class PlaylistsRepositoryImpl implements PlaylistsRepository {
  final String path;

  final PlaylistsDataSource _dataSource = PlaylistsDataSource();

  List<Playlist> _playlists = [];
  bool _isLoaded = false;

  PlaylistsRepositoryImpl({ required this.path });

  @override
  Future<List<Playlist>> getPlaylists() async {
    await _load();
    return List.unmodifiable(_playlists);
  }

  @override
  Future<void> createPlaylist(Playlist playlist) async {
    await _load();
    _playlists.add(playlist);
    await _save();
  }

  @override
  Future<void> removePlaylist(String playlist) async {
    await removePlaylists({playlist});
  }

  @override
  Future<void> removePlaylists(Set<String> playlists) async {
    await _load();
    _playlists.removeWhere((playlist) => playlists.contains(playlist.name));
    await _save();
  }

  @override
  Future<void> editPlaylist(String playlist, Playlist newPlaylist) async {
    await _load();
    _playlists[_playlists.indexWhere((item) => item.name == playlist)] = newPlaylist;
    await _save();
  }

  Future<void> _load() async {
    if (_isLoaded) return;

    _playlists = await _dataSource.load(path);
    _isLoaded = true;
  }

  Future<void> _save() async {
    await _dataSource.save(path, _playlists);
  }
}