import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:vert_music/features/tags/data/tag_data_source.dart';
import 'package:vert_music/features/tags/domain/tag.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';

class TagRepositoryImpl implements TagRepository {
  final TagDataSource _dataSource;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  TagRepositoryImpl({required Database database}): _dataSource = TagDataSource(database);

  @override
  Future<Set<Tag>> getTags() => _dataSource.getTags();

  @override
  Future<Set<Tag>> getTrackTags(String track) => _dataSource.getTrackTags(track);

  @override
  Future<Map<String, Set<Tag>>> getTracksTags() => _dataSource.getTracksTags();

  @override
  Future<Set<String>> getTagTracks(String tag) => _dataSource.getTagTracks(tag);

  @override
  Future<void> addTrackTag(String track, String tag) => addTrackTags(track, {tag});

  @override
  Future<void> addTrackTags(String track, Set<String> tags) => addTagsToTracks(tags, {track});

  @override
  Future<void> removeTrackTag(String track, String tag) => removeTrackTags(track, {tag});

  @override
  Future<void> removeTrackTags(String track, Set<String> tags) => _mutate(() => _dataSource.removeTagsFromTrack(track, tags));

  @override
  Future<void> createTag(Tag tag) => _mutate(() => _dataSource.createTag(tag));

  @override
  Future<void> removeTag(String tag) => removeTags({tag});

  @override
  Future<void> removeTags(Set<String> tags) => _mutate(() => _dataSource.removeTags(tags));

  @override
  Future<void> editTag(String tag, Tag newTag) => _mutate(() => _dataSource.editTag(tag, newTag));

  @override
  Future<void> setTagTracks(String tag, Set<String> tracks) => _mutate(() => _dataSource.setTagTracks(tag, tracks));

  @override
  Future<void> addTagsToTracks(Set<String> tags, Set<String> tracks) => _mutate(() => _dataSource.addTagsToTracks(tags, tracks));

  @override
  Stream<void> get changes => _changes.stream;

  Future<void> _mutate(Future<void> Function() action) async {
    await action();
    _changes.add(null);
  }
}