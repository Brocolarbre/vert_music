import 'package:sqflite/sqflite.dart';
import 'package:vert_music/features/playlists/data/playlists_data_source.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';

class PlaylistRepositoryImpl implements PlaylistRepository {
  final PlaylistsDataSource _dataSource;

  PlaylistRepositoryImpl({required Database database}) : _dataSource = PlaylistsDataSource(database);

  @override
  Future<Set<Playlist>> getPlaylists() => _dataSource.getPlaylists();

  @override
  Future<void> createPlaylist(Playlist playlist) => _dataSource.createPlaylist(playlist);

  @override
  Future<void> removePlaylist(String playlist) => removePlaylists({playlist});

  @override
  Future<void> removePlaylists(Set<String> playlists) => _dataSource.removePlaylists(playlists);

  @override
  Future<void> editPlaylist(String playlist, Playlist newPlaylist) => _dataSource.editPlaylist(playlist, newPlaylist);

  @override
  Future<void> addTrackToPlaylist(String track, String playlist) => _dataSource.addTrackToPlaylist(track, playlist);

  @override
  Future<void> removeTrackFromPlaylist(String track, String playlist) => _dataSource.removeTrackFromPlaylist(track, playlist);

  @override
  Future<void> reorderPlaylist(String playlist, List<String> orderedTracks) => _dataSource.setPlaylistOrder(playlist, orderedTracks);
}