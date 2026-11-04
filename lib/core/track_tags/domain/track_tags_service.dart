import 'package:music_player/core/track_tags/domain/track_tag.dart';

abstract class TrackTagsService {
  Future<Set<TrackTag>> getTags();
  Future<Set<TrackTag>> getTrackTags(String track);
  Future<Map<String, Set<TrackTag>>> getTracksTags();
  Future<Set<String>> getTagTracks(String tag);

  Future<void> addTrackTag(String track, String tag);
  Future<void> addTrackTags(String track, Set<String> tags);
  Future<void> removeTrackTag(String track, String tag);
  Future<void> removeTrackTags(String track, Set<String> tags);

  Future<void> createTag(TrackTag tag);
  Future<void> removeTag(String tag);
  Future<void> removeTags(Set<String> tags);
  Future<void> editTag(String tag, TrackTag newTag);

  Future<void> setTagTracks(String tag, Set<String> tracks);
  Future<void> addTagsToTracks(Set<String> tags, Set<String> tracks);
}