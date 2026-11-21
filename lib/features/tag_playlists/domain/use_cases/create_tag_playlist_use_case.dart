import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_repository.dart';

class CreateTagPlaylistUseCase {
  final TagPlaylistRepository repository;

  const CreateTagPlaylistUseCase(this.repository);

  Future<void> call(TagPlaylist tagPlaylist) async {
    final trimmedName = tagPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('Tag playlist name cannot be empty.');
    }

    if (tagPlaylist.filter.tags.isEmpty) {
      throw ArgumentError('A tag playlist filter must contain at least one tag.');
    }

    final tagPlaylists = await repository.getTagPlaylists();

    if (tagPlaylists.any((item) => item.name == trimmedName)) {
      throw ArgumentError('A tag playlist with this name already exists.');
    }

    await repository.createTagPlaylist(tagPlaylist.copyWith(name: trimmedName));
  }
}