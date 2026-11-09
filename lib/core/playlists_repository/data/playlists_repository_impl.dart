import 'package:music_player/core/playlists_repository/data/playlists_data_source.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';

class PlaylistsRepositoryImpl implements PlaylistsRepository {
  final String path;

  final PlaylistsDataSource _dataSource = PlaylistsDataSource();

  Set<Playlist> _playlists = {};
  bool _isLoaded = false;

  PlaylistsRepositoryImpl({required this.path});

  @override
  Future<Set<Playlist>> getPlaylists() async {
    await _load();
    return Set.unmodifiable(_playlists);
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

    final oldPlaylist = _playlists.firstWhere((item) => item.name == playlist);
    
    _playlists.remove(oldPlaylist);
    _playlists.add(newPlaylist);

    await _save();
  }

  @override
  Future<void> addTrackToPlaylist(String track, String playlist) async {
    await _load();

    final oldPlaylist = _playlists.firstWhere((item) => item.name == playlist);

    final updatedPlaylist = Playlist(
      name: oldPlaylist.name,
      color: oldPlaylist.color,
      tracks: {...oldPlaylist.tracks, track},
    );

    _playlists.remove(oldPlaylist);
    _playlists.add(updatedPlaylist);

    await _save();
  }

  @override
  Future<void> removeTrackFromPlaylist(String track, String playlist) async {
    await _load();

    final oldPlaylist = _playlists.firstWhere((item) => item.name == playlist);

    final updatedPlaylist = Playlist(
      name: oldPlaylist.name,
      color: oldPlaylist.color,
      tracks: {...oldPlaylist.tracks}..remove(track),
    );

    _playlists.remove(oldPlaylist);
    _playlists.add(updatedPlaylist);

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