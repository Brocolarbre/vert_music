import 'package:vert_music/features/tags/domain/tag.dart';

abstract class TagRepository {
  Future<Set<Tag>> getTags();
  Future<Set<Tag>> getTrackTags(String track);
  Future<Map<String, Set<Tag>>> getTracksTags();
  Future<Set<String>> getTagTracks(String tag);

  Future<void> addTrackTag(String track, String tag);
  Future<void> addTrackTags(String track, Set<String> tags);
  Future<void> removeTrackTag(String track, String tag);
  Future<void> removeTrackTags(String track, Set<String> tags);

  Future<void> createTag(Tag tag);
  Future<void> removeTag(String tag);
  Future<void> removeTags(Set<String> tags);
  Future<void> editTag(String tag, Tag newTag);

  Future<void> setTagTracks(String tag, Set<String> tracks);
  Future<void> addTagsToTracks(Set<String> tags, Set<String> tracks);

  Stream<void> get changes;
}