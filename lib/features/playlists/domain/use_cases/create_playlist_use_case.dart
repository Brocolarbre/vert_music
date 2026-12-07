import 'package:vert_music/features/playlists/domain/exceptions/playlist_exceptions.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';

class CreatePlaylistUseCase {
  final PlaylistRepository repository;

  const CreatePlaylistUseCase(this.repository);

  Future<void> call(Playlist playlist) async {
    final trimmedName = playlist.name.trim();

    if (trimmedName.isEmpty) {
      throw const PlaylistNameEmpty();
    }

    if (playlist.tracks.isEmpty) {
      throw const PlaylistEmpty();
    }

    final playlists = await repository.getPlaylists();

    if (playlists.any((item) => item.name == trimmedName)) {
      throw const PlaylistNameTaken();
    }

    await repository.createPlaylist(playlist.copyWith(name: trimmedName));
  }
}