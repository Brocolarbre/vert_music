import 'package:music_player/core/track_tags/data/track_tags_data_source.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';

class TrackTagsServiceImpl implements TrackTagsService {
  final String tagsPath;
  final String tracksTagsPath;

  final TrackTagsDataSource _dataSource = TrackTagsDataSource();

  Map<String, TrackTag> _tags = {};
  Map<String, List<String>> _trackTags = {};

  bool _loaded = false;

  TrackTagsServiceImpl({ required this.tagsPath, required this.tracksTagsPath });

  Future<void> load() async {
    if (_loaded) {
      return;
    }

    _tags = await _dataSource.loadTags(tagsPath);
    _trackTags = await _dataSource.loadTrackTags(tracksTagsPath);

    _loaded = true;
  }

  @override
  Future<List<TrackTag>> getTags() async {
    await load();
    return _tags.values.toList();
  }

  @override
  Future<List<TrackTag>> getTrackTags(String trackPath) async {
    await load();

    final tagNames = _trackTags[trackPath] ?? [];
    return tagNames.map((name) => _tags[name]).whereType<TrackTag>().toList();
  }

  @override
  Future<Map<String, List<TrackTag>>> getTracksTags() async {
    await load();

    return {
      for (final entry in _trackTags.entries)
        entry.key: entry.value.map((name) => _tags[name]).whereType<TrackTag>().toList(),
    };
  }

  @override
  Future<List<String>> getTagTracks(TrackTag tag) async {
    await load();

    return _trackTags.entries.where((entry) => entry.value.contains(tag.name)).map((entry) => entry.key).toList();
  }

  @override
  Future<void> addTrackTag(String trackPath, String tagName) async {
    await load();

    final tags = _trackTags.putIfAbsent(trackPath, () => []);

    if (!tags.contains(tagName)) {
      tags.add(tagName);
      await _saveTracksTags();
    }
  }

  @override
  Future<void> removeTrackTag(String trackPath, String tagName) async {
    await load();

    final tags = _trackTags[trackPath];

    if (tags == null) {
      return;
    }

    tags.remove(tagName);

    if (tags.isEmpty) {
      _trackTags.remove(trackPath);
    }

    await _saveTracksTags();
  }

  @override
  Future<void> createTag(TrackTag tag) async {
    await load();

    _tags[tag.name] = tag;

    await _saveTags();
  }

  @override
  Future<void> removeTag(TrackTag tag) async {
    await load();

    _tags.remove(tag.name);

    for (final tags in _trackTags.values) {
      tags.remove(tag.name);
    }

    await _saveTags();
    await _saveTracksTags();
  }

  @override
  Future<void> editTag(TrackTag tag, TrackTag newTag) async {
    await load();

    if (tag.name != newTag.name) {
      for (final tags in _trackTags.values) {
        final index = tags.indexOf(tag.name);

        if (index != -1) {
          tags[index] = newTag.name;
        }
      }

      _tags.remove(tag.name);
    }

    _tags[newTag.name] = newTag;

    await _saveTags();
    await _saveTracksTags();
  }

  Future<void> _saveTags() async {
    await _dataSource.saveTags(tagsPath, _tags.values.toList());
  }
  
  Future<void> _saveTracksTags() async {
    await _dataSource.saveTracksTags(tracksTagsPath, _trackTags);
  }
}