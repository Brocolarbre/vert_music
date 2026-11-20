import 'package:music_player/features/library/metadata/domain/metadata.dart';

abstract class MetadataRepository {
  Future<Metadata> getMetadata(String track);
  Future<String?> getArtworkPath(String track);
  Future<String> getPlaceholderArtworkPath();
}