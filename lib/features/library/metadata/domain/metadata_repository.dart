import 'package:vert_music/features/library/metadata/domain/metadata.dart';

abstract class MetadataRepository {
  Future<Metadata> getMetadata(String track);
  Future<String?> getArtworkPath(String track);
  Future<String> getPlaceholderArtworkPath();
}