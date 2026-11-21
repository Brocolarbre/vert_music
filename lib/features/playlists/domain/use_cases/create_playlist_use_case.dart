import 'package:music_player/features/playlists/domain/playlist.dart';
import 'package:music_player/features/playlists/domain/playlist_repository.dart';

class CreatePlaylistUseCase {
  final PlaylistRepository repository;

  const CreatePlaylistUseCase(this.repository);

  Future<void> call(Playlist playlist) async {
    final trimmedName = playlist.name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('A playlist name cannot be empty.');
    }

    if (playlist.tracks.isEmpty) {
      throw ArgumentError('A playlist must contain at least one track.');
    }

    final playlists = await repository.getPlaylists();

    if (playlists.any((item) => item.name == trimmedName)) {
      throw ArgumentError('A playlist with this name already exists.');
    }

    await repository.createPlaylist(playlist.copyWith(name: trimmedName));
  }
}