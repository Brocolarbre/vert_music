import 'package:music_player/core/track_tags/data/track_tags_data_source.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';

class TrackTagsServiceImpl implements TrackTagsService {
  final String tagsPath;
  final String tracksTagsPath;

  final TrackTagsDataSource _dataSource = TrackTagsDataSource();

  Map<String, TrackTag> _tags = {};
  Map<String, Set<String>> _tracksTags = {};

  bool _isLoaded = false;

  TrackTagsServiceImpl({
    required this.tagsPath,
    required this.tracksTagsPath
  });

  @override
  Future<Set<TrackTag>> getTags() async {
    await _load();
    return _tags.values.toSet();
  }

  @override
  Future<Set<TrackTag>> getTrackTags(String track) async {
    await _load();

    final tagNames = _tracksTags[track] ?? {};
    return tagNames.map((name) => _tags[name]).whereType<TrackTag>().toSet();
  }

  @override
  Future<Map<String, Set<TrackTag>>> getTracksTags() async {
    await _load();

    return {
      for (final entry in _tracksTags.entries)
        entry.key: entry.value.map((name) => _tags[name]).whereType<TrackTag>().toSet(),
    };
  }

  @override
  Future<Set<String>> getTagTracks(String tag) async {
    await _load();

    return _tracksTags.entries.where((entry) => entry.value.contains(tag)).map((entry) => entry.key).toSet();
  }

  @override
  Future<void> addTrackTag(String track, String tag) async {
    await addTrackTags(track, {tag});
  }

  @override
  Future<void> addTrackTags(String track, Set<String> tags) async {
    await _load();

    _tracksTags.putIfAbsent(track, () => {}).addAll(tags);

    await _saveTracksTags();
  }

  @override
  Future<void> removeTrackTag(String track, String tag) async {
    await removeTrackTags(track, {tag});
  }

  @override
  Future<void> removeTrackTags(String track, Set<String> tags) async {
    await _load();

    final trackTags = _tracksTags[track];

    if (trackTags == null) return;

    trackTags.removeAll(tags);

    if (trackTags.isEmpty) {
      _tracksTags.remove(track);
    }

    await _saveTracksTags();
  }

  @override
  Future<void> createTag(TrackTag tag) async {
    await _load();

    _tags[tag.name] = tag;

    await _saveTags();
  }

  @override
  Future<void> removeTag(String tag) async {
    await removeTags({tag});
  }

  @override
  Future<void> removeTags(Set<String> tags) async {
    await _load();

    for (final tag in tags) {
      _tags.remove(tag);

      for (final tags in _tracksTags.values) {
        tags.remove(tag);
      }
    }

    await _saveTags();
    await _saveTracksTags();
  }

  @override
  Future<void> editTag(String tag, TrackTag newTag) async {
    await _load();

    if (tag != newTag.name) {
      for (final tags in _tracksTags.values) {
        if (tags.remove(tag)) {
          tags.add(newTag.name);
        }
      }

      _tags.remove(tag);
    }

    _tags[newTag.name] = newTag;

    await _saveTags();
    await _saveTracksTags();
  }

  @override
  Future<void> setTagTracks(String tag, Set<String> tracks) async {
    await _load();

    final currentlyAssignedTracks = _tracksTags.entries.where((entry) => entry.value.contains(tag)).map((entry) => entry.key).toSet();

    final tracksToAddTag = tracks.difference(currentlyAssignedTracks);
    final tracksToRemoveTag = currentlyAssignedTracks.difference(tracks);

    for (final track in tracksToAddTag) {
      _tracksTags.putIfAbsent(track, () => {}).add(tag);
    }

    for (final track in tracksToRemoveTag) {
      final trackTags = _tracksTags[track]!;

      trackTags.remove(tag);

      if (trackTags.isEmpty) {
        _tracksTags.remove(track);
      }
    }

    if (tracksToAddTag.isEmpty && tracksToRemoveTag.isEmpty) return;

    await _saveTracksTags();
  }

  @override
  Future<void> addTagsToTracks(Set<String> tags, Set<String> tracks) async {
    await _load();

    for (var track in tracks) {
      _tracksTags.putIfAbsent(track, () => {}).addAll(tags);
    }

    await _saveTracksTags();
  }

  Future<void> _load() async {
    if (_isLoaded) return;

    _tags = await _dataSource.loadTags(tagsPath);
    _tracksTags = await _dataSource.loadTracksTags(tracksTagsPath);

    _isLoaded = true;
  }

  Future<void> _saveTags() async {
    await _dataSource.saveTags(tagsPath, _tags.values.toSet());
  }
  
  Future<void> _saveTracksTags() async {
    await _dataSource.saveTracksTags(tracksTagsPath, _tracksTags);
  }
}