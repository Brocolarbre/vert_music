import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';

class EditPlaylistUseCase {
  final PlaylistRepository repository;

  const EditPlaylistUseCase(this.repository);

  Future<void> call(String playlist, Playlist newPlaylist) async {
    final trimmedName = newPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('A playlist name cannot be empty.');
    }

    if (newPlaylist.tracks.isEmpty) {
      throw ArgumentError('A playlist must contain at least one track.');
    }

    final playlists = await repository.getPlaylists();

    if (newPlaylist.name != playlist && playlists.any((item) => item.name == trimmedName)) {
      throw ArgumentError('A playlist with this name already exists.');
    }

    await repository.editPlaylist(playlist, newPlaylist.copyWith(name: trimmedName));
  }
}