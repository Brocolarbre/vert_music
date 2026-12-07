import 'package:vert_music/features/playlists/domain/exceptions/playlist_exceptions.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';

class EditPlaylistUseCase {
  final PlaylistRepository repository;

  const EditPlaylistUseCase(this.repository);

  Future<void> call(String playlist, Playlist newPlaylist) async {
    final trimmedName = newPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw const PlaylistNameEmpty();
    }

    if (newPlaylist.tracks.isEmpty) {
      throw const PlaylistEmpty();
    }

    final playlists = await repository.getPlaylists();

    if (newPlaylist.name != playlist && playlists.any((item) => item.name == trimmedName)) {
      throw const PlaylistNameTaken();
    }

    await repository.editPlaylist(playlist, newPlaylist.copyWith(name: trimmedName));
  }
}