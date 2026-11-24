import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';

class LoaderServiceImpl implements LoaderService {
  final MetadataRepository metadataRepository;
  final TagRepository tagRepository;

  LoaderServiceImpl({
    required this.metadataRepository,
    required this.tagRepository,
  });

  @override
  Future<Set<Track>> loadTracks(Set<String> tracks) async {
    return (await Future.wait(
      tracks.map((path) async {
        final metadata = await metadataRepository.getMetadata(path);
        final tags = await tagRepository.getTrackTags(path);

        return Track(
          path: path,
          metadata: metadata,
          tags: tags,
        );
      }),
    )).toSet();
  }
}