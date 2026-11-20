import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';

abstract class TagPlaylistRepository {
  Future<Set<TagPlaylist>> getTagPlaylists();

  Future<void> createTagPlaylist(TagPlaylist tagPlaylist);
  Future<void> removeTagPlaylist(String tagPlaylist);
  Future<void> editTagPlaylist(String tagPlaylist, TagPlaylist newTagPlaylist);
}