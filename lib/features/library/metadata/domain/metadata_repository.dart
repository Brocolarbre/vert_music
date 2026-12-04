import 'package:vert_music/features/library/metadata/domain/metadata.dart';

abstract class MetadataRepository {
  Future<Map<String, Metadata>> getMetadataFor(Iterable<String> tracks);
  Future<Metadata> getMetadata(String track);
  Future<String?> getArtworkPath(String track);
  Future<String> getPlaceholderArtworkPath();
  Future<void> invalidate(Iterable<String> tracks);
}