import 'package:music_player/core/playlists_repository/domain/playlist.dart';

abstract class PlaylistsRepository {
  Future<Set<Playlist>> getPlaylists();

  Future<void> createPlaylist(Playlist playlist);
  Future<void> removePlaylist(String playlist);
  Future<void> removePlaylists(Set<String> playlists);
  Future<void> editPlaylist(String playlist, Playlist newPlaylist);

  Future<void> addTrackToPlaylist(String track, String playlist);
  Future<void> removeTrackFromPlaylist(String track, String playlist);
}