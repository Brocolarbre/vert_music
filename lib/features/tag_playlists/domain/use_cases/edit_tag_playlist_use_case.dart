import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_repository.dart';

class EditTagPlaylistUseCase {
  final TagPlaylistRepository repository;

  const EditTagPlaylistUseCase(this.repository);

  Future<void> call(String tagPlaylist, TagPlaylist newTagPlaylist) async {
    final trimmedName = newTagPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('A tag playlist name cannot be empty.');
    }

    if (newTagPlaylist.filter.tags.isEmpty) {
      throw ArgumentError('A tag playlist filter must contain at least one tag.');
    }

    final tagPlaylists = await repository.getTagPlaylists();

    if (newTagPlaylist.name != tagPlaylist && tagPlaylists.any((item) => item.name == trimmedName)) {
      throw ArgumentError('A tag playlist with this name already exists.');
    }

    await repository.editTagPlaylist(tagPlaylist, newTagPlaylist);
  }
}