import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:music_player/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';

class CreateDynamicPlaylistUseCase {
  final DynamicPlaylistRepository repository;

  const CreateDynamicPlaylistUseCase(this.repository);

  Future<void> call(DynamicPlaylist dynamicPlaylist) async {
    final trimmedName = dynamicPlaylist.name.trim();

    if (trimmedName.isEmpty) {
      throw ArgumentError('Dynamic playlist name cannot be empty.');
    }

    if (dynamicPlaylist.filter.tags.isEmpty) {
      throw ArgumentError('A dynamic playlist filter must contain at least one tag.');
    }

    final dynamicPlaylists = await repository.getDynamicPlaylists();

    if (dynamicPlaylists.any((item) => item.name == trimmedName)) {
      throw ArgumentError('A dynamic playlist with this name already exists.');
    }

    await repository.createDynamicPlaylist(dynamicPlaylist.copyWith(name: trimmedName));
  }
}