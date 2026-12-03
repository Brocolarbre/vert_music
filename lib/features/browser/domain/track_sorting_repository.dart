import 'package:vert_music/features/browser/domain/track_sorting.dart';

abstract class TrackSortingRepository {
  Future<TrackSorting?> getScreenSorting(String screen);
  Future<void> setScreenSorting(String screen, TrackSorting sorting);

  Future<TrackSorting?> getPlaylistSorting(String playlist);
  Future<void> setPlaylistSorting(String playlist, TrackSorting sorting);
}