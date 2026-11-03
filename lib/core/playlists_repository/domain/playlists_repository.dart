import 'package:music_player/core/playlists_repository/domain/playlist.dart';

abstract class PlaylistsRepository {
  Future<List<Playlist>> getPlaylists();

  Future<void> createPlaylist(Playlist playlist);
  Future<void> removePlaylist(String playlist);
  Future<void> removePlaylists(Set<String> playlists);
  Future<void> editPlaylist(String playlist, Playlist newPlaylist);
}