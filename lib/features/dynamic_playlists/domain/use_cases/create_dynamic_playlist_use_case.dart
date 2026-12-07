import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:vert_music/features/dynamic_playlists/domain/exceptions/dynamic_playlist_exceptions.dart';

class CreateDynamicPlaylistUseCase {
  final DynamicPlaylistRepository repository;

  const CreateDynamicPlaylistUseCase(this.repository);

  Future<void> call(DynamicPlaylist dynamicPlaylist) async {
    final trimmedName = dynamicPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw const DynamicPlaylistNameEmpty();
    }

    if (dynamicPlaylist.filter.tags.isEmpty) {
      throw const DynamicPlaylistFilterEmpty();
    }

    final dynamicPlaylists = await repository.getDynamicPlaylists();

    if (dynamicPlaylists.any((item) => item.name == trimmedName)) {
      throw const DynamicPlaylistNameTaken();
    }

    await repository.createDynamicPlaylist(dynamicPlaylist.copyWith(name: trimmedName));
  }
}