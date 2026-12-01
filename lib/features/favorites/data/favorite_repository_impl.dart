import 'package:sqflite/sqflite.dart';
import 'package:vert_music/features/favorites/data/favorite_data_source.dart';
import 'package:vert_music/features/favorites/domain/favorite_repository.dart';

class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteDataSource _dataSource;

  FavoriteRepositoryImpl({required Database database})
    : _dataSource = FavoriteDataSource(database);

  @override
  Future<Set<String>> getFavorites() => _dataSource.getAll();

  @override
  Future<bool> isFavorite(String track) => _dataSource.isFavorite(track);

  @override
  Future<void> setFavorite(String track, bool favorite) => _dataSource.setFavorite(track, favorite);
}