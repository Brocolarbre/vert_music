import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';

abstract class TagPlaylistsRepository {
  Future<List<TagPlaylist>> getTagPlaylists();

  Future<void> createTagPlaylist(TagPlaylist playlist);
  Future<void> removeTagPlaylist(TagPlaylist playlist);
  Future<void> editTagPlaylist(TagPlaylist playlist, TagPlaylist newPlaylist);
}