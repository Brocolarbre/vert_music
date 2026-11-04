import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';

abstract class TagPlaylistsRepository {
  Future<Set<TagPlaylist>> getTagPlaylists();

  Future<void> createTagPlaylist(TagPlaylist tagPlaylist);
  Future<void> removeTagPlaylist(String tagPlaylist);
  Future<void> editTagPlaylist(String tagPlaylist, TagPlaylist newTagPlaylist);
}