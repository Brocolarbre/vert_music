abstract class TrackFavoritesService {
  Future<bool> isFavorite(String track);
  Future<void> setFavorite(String track, bool isFavorite);
}