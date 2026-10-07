import 'package:music_player/core/track_tags/domain/track_tag.dart';

abstract class TrackTagsService {
  Future<List<TrackTag>> getTags();
  Future<List<TrackTag>> getTrackTags(String trackPath);
  Future<Map<String, List<TrackTag>>> getTracksTags();
  Future<List<String>> getTagTracks(TrackTag tag);

  Future<void> addTrackTag(String trackPath, String tagName);
  Future<void> removeTrackTag(String trackPath, String tagName);

  Future<void> createTag(TrackTag tag);
  Future<void> removeTag(TrackTag tag);
  Future<void> editTag(TrackTag tag, TrackTag newTag);
}