import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_metadata/domain/track_metadata_service.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';

class TrackLoaderImpl implements TrackLoader {
  final TrackMetadataService metadataService;
  final TrackTagsService tagsService;
  final TrackFavoritesService favoritesService;

  TrackLoaderImpl({
    required this.metadataService,
    required this.tagsService,
    required this.favoritesService,
  });

  @override
  Future<Set<Track>> loadTracks(Set<String> paths) async {
    final tracks = await Future.wait(
      paths.map((path) async {
        final metadata = await metadataService.getTrackMetadata(path);
        final tags = await tagsService.getTrackTags(path);
        final isFavorite = await favoritesService.isFavorite(path);

        return Track(
          path: path,
          metadata: metadata,
          tags: tags,
          isFavorite: isFavorite,
        );
      }),
    );

    return tracks.toSet();
  }
}