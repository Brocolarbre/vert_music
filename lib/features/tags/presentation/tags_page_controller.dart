import 'package:flutter/foundation.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';

class TagsPageController extends ChangeNotifier {
  final TrackTagsService tagsService;

  List<TrackTag> _tags = [];
  Map<String, List<TrackTag>> _tracksTags = {};

  TagsPageController({ required this.tagsService });

  List<TrackTag> get tags => List.unmodifiable(_tags);
  Map<String, List<TrackTag>> get tracksTags => Map.unmodifiable(_tracksTags);

  Future<void> load() async {
    _tags = await tagsService.getTags();
    _tracksTags = await tagsService.getTracksTags();

    notifyListeners();
  }

  Future<void> createTag(TrackTag tag) async {
    await tagsService.createTag(tag);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> removeTags(List<TrackTag> tagsToRemove) async {
    for(var tag in tagsToRemove) {
        await tagsService.removeTag(tag);
    }
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> removeTag(TrackTag tag) async {
    await tagsService.removeTag(tag);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> editTag(TrackTag tag, TrackTag newTag) async {
    await tagsService.editTag(tag, newTag);
    _tags = await tagsService.getTags();

    notifyListeners();
  }

  Future<void> addTagsToTracks(List<String> tracks, List<TrackTag> tags) async {
    for (var track in tracks) {
      for (var tag in tags) {
        await tagsService.addTrackTag(track, tag.name);
      }
    }
    _tracksTags = await tagsService.getTracksTags();

    notifyListeners();
  }

  Future<void> setTagTracks(TrackTag tag, Set<String> tracks) async {
    final currentlyAssigned = _tracksTags.entries.where((entry) => entry.value.any((existingTag) => existingTag.name == tag.name)).map((entry) => entry.key).toSet();

    for (final path in tracks.difference(currentlyAssigned)) {
      await tagsService.addTrackTag(path, tag.name);
    }

    for (final path in currentlyAssigned.difference(tracks)) {
      await tagsService.removeTrackTag(path, tag.name);
    }

    _tracksTags = await tagsService.getTracksTags();
    notifyListeners();
  }
}