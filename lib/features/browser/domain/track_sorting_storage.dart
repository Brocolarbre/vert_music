import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';

class TrackSortingStorage {
  final Future<TrackSorting?> Function() read;
  final Future<void> Function(TrackSorting sorting) write;

  const TrackSortingStorage({
    required this.read,
    required this.write,
  });

  factory TrackSortingStorage.screen(TrackSortingRepository repository, String screen) {
    return TrackSortingStorage(
      read: () => repository.getScreenSorting(screen),
      write: (sorting) => repository.setScreenSorting(screen, sorting),
    );
  }

  factory TrackSortingStorage.playlist(TrackSortingRepository repository, String playlist) {
    return TrackSortingStorage(
      read: () => repository.getPlaylistSorting(playlist),
      write: (sorting) => repository.setPlaylistSorting(playlist, sorting),
    );
  }

}