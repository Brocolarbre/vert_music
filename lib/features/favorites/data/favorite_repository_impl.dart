import 'package:music_player/features/favorites/data/favorite_data_source.dart';
import 'package:music_player/features/favorites/domain/favorite_repository.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final String path;
  final FavoriteDataSource _dataSource = FavoriteDataSource();

  Set<String> _favorites = {};
  bool _isLoaded = false;

  FavoriteRepositoryImpl({required this.path});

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
  Future<void> setFavorite(String track, bool favorite) async {
    if (favorite) {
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