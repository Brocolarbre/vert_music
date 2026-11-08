abstract class TrackFavoritesService {
  Future<Set<String>> getFavorites();
  Future<bool> isFavorite(String track);
  Future<void> setFavorite(String track, bool isFavorite);
}