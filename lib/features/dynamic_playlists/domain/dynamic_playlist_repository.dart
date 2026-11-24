import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist.dart';

abstract class DynamicPlaylistRepository {
  Future<Set<DynamicPlaylist>> getDynamicPlaylists();

  Future<void> createDynamicPlaylist(DynamicPlaylist dynamicPlaylist);
  Future<void> removeDynamicPlaylist(String dynamicPlaylist);
  Future<void> editDynamicPlaylist(String dynamicPlaylist, DynamicPlaylist newDynamicPlaylist);
}