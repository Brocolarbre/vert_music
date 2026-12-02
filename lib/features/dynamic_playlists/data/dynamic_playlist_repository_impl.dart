import 'package:sqflite/sqflite.dart';
import 'package:vert_music/features/dynamic_playlists/data/dynamic_playlist_data_source.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';

class DynamicPlaylistRepositoryImpl implements DynamicPlaylistRepository {
  final DynamicPlaylistDataSource _dataSource;

  DynamicPlaylistRepositoryImpl({required Database database}) : _dataSource = DynamicPlaylistDataSource(database);

  @override
  Future<Set<DynamicPlaylist>> getDynamicPlaylists() => _dataSource.getDynamicPlaylists();

  @override
  Future<void> createDynamicPlaylist(DynamicPlaylist dynamicPlaylist) => _dataSource.createDynamicPlaylist(dynamicPlaylist);

  @override
  Future<void> removeDynamicPlaylist(String dynamicPlaylist) => _dataSource.removeDynamicPlaylist(dynamicPlaylist);

  @override
  Future<void> editDynamicPlaylist(String dynamicPlaylist, DynamicPlaylist newDynamicPlaylist) => _dataSource.editDynamicPlaylist(dynamicPlaylist, newDynamicPlaylist);
}