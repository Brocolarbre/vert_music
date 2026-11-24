import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';

class EditDynamicPlaylistUseCase {
  final DynamicPlaylistRepository repository;

  const EditDynamicPlaylistUseCase(this.repository);

  Future<void> call(String dynamicPlaylist, DynamicPlaylist newDynamicPlaylist) async {
    final trimmedName = newDynamicPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('A dynamic playlist name cannot be empty.');
    }

    if (newDynamicPlaylist.filter.tags.isEmpty) {
      throw ArgumentError('A dynamic playlist filter must contain at least one tag.');
    }

    final dynamicPlaylists = await repository.getDynamicPlaylists();

    if (newDynamicPlaylist.name != dynamicPlaylist && dynamicPlaylists.any((item) => item.name == trimmedName)) {
      throw ArgumentError('A dynamic playlist with this name already exists.');
    }

    await repository.editDynamicPlaylist(dynamicPlaylist, newDynamicPlaylist);
  }
}