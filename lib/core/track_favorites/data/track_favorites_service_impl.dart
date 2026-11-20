import 'package:music_player/core/track_favorites/data/track_favorites_data_source.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';

class TrackFavoritesServiceImpl implements TrackFavoritesService {
  final String path;
  final TrackFavoritesDataSource _dataSource = TrackFavoritesDataSource();

  Set<String> _favorites = {};
  bool _isLoaded = false;

  TrackFavoritesServiceImpl({required this.path});

  @override
  Future<Set<String>> getFavorites() async {
    await _load();
    return Set.unmodifiable(_favorites);
  }

  @override
  Future<bool> isFavorite(String track) async {
    await _load();
    return _favorites.contains(track);
  }

  @override
  Future<void> setFavorite(String track, bool isFavorite) async {
    if (isFavorite) {
      _favorites.add(track);
    } else {
      _favorites.remove(track);
    }

    await _save();
  }

  Future<void> _load() async {
    if (_isLoaded) return;

    _favorites = await _dataSource.load(path);
    _isLoaded = true;
  }

  Future<void> _save() async {
    await _dataSource.save(path, _favorites);
  }
}