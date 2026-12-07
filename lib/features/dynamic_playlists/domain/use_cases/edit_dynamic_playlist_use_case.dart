import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:vert_music/features/dynamic_playlists/domain/exceptions/dynamic_playlist_exceptions.dart';

class EditDynamicPlaylistUseCase {
  final DynamicPlaylistRepository repository;

  const EditDynamicPlaylistUseCase(this.repository);

  Future<void> call(String dynamicPlaylist, DynamicPlaylist newDynamicPlaylist) async {
    final trimmedName = newDynamicPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw const DynamicPlaylistNameEmpty();
    }

    if (newDynamicPlaylist.filter.tags.isEmpty) {
      throw const DynamicPlaylistFilterEmpty();
    }

    final dynamicPlaylists = await repository.getDynamicPlaylists();

    if (trimmedName != dynamicPlaylist && dynamicPlaylists.any((item) => item.name == trimmedName)) {
      throw const DynamicPlaylistNameTaken();
    }

    await repository.editDynamicPlaylist(dynamicPlaylist, newDynamicPlaylist);
  }
}