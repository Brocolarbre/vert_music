import 'package:music_player/core/tag_playlists_repository/data/tag_playlists_data_source.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';

class TagPlaylistsRepositoryImpl implements TagPlaylistsRepository {
  final String path;
  final TagPlaylistsDataSource _dataSource = TagPlaylistsDataSource();

  List<TagPlaylist> _tagPlaylists = [];
  bool _isLoaded = false;

  TagPlaylistsRepositoryImpl({ required this.path });

  @override
  Future<List<TagPlaylist>> getTagPlaylists() async {
    await _load();
    return List.unmodifiable(_tagPlaylists);
  }

  @override
  Future<void> createTagPlaylist(TagPlaylist playlist) async {
    await _load();
    _tagPlaylists.add(playlist);
    await _save();
  }

  @override
  Future<void> removeTagPlaylist(TagPlaylist playlist) async {
    await _load();
    _tagPlaylists.remove(playlist);
    await _save();
  }

  @override
  Future<void> editTagPlaylist(TagPlaylist playlist, TagPlaylist newPlaylist) async {
    await _load();
    _tagPlaylists[_tagPlaylists.indexOf(playlist)] = newPlaylist;
    await _save();
  }

  Future<void> _load() async {
    if (_isLoaded) return;

    _tagPlaylists = await _dataSource.load(path);
    _isLoaded = true;
  }

  Future<void> _save() async {
    await _dataSource.save(path, _tagPlaylists);
  }
}