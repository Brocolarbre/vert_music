import 'package:music_player/features/tag_playlists/data/tag_playlist_data_source.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_repository.dart';

class TagPlaylistRepositoryImpl implements TagPlaylistRepository {
  final String path;
  final TagPlaylistDataSource _dataSource = TagPlaylistDataSource();

  Set<TagPlaylist> _tagPlaylists = {};
  bool _isLoaded = false;

  TagPlaylistRepositoryImpl({required this.path});

  @override
  Future<Set<TagPlaylist>> getTagPlaylists() async {
    await _load();
    return Set.unmodifiable(_tagPlaylists);
  }

  @override
  Future<void> createTagPlaylist(TagPlaylist tagPlaylist) async {
    await _load();
    _tagPlaylists.add(tagPlaylist);
    await _save();
  }

  @override
  Future<void> removeTagPlaylist(String tagPlaylist) async {
    await _load();
    _tagPlaylists.removeWhere((item) => item.name == tagPlaylist);
    await _save();
  }

  @override
  Future<void> editTagPlaylist(String tagPlaylist, TagPlaylist newTagPlaylist) async {
    await _load();

    final oldTagPlaylist = _tagPlaylists.firstWhere((item) => item.name == tagPlaylist);
    
    _tagPlaylists.remove(oldTagPlaylist);
    _tagPlaylists.add(newTagPlaylist);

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