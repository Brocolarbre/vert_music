import 'dart:async';
import 'package:flutter/material.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_selector.dart';
import 'package:music_player/shared/widgets/label/label_editor.dart';
import 'package:music_player/features/tags/presentation/tag_main_bar.dart';
import 'package:music_player/features/tags/presentation/tag_selection_bar.dart';
import 'package:music_player/shared/widgets/tag/tag_selection_view.dart';
import 'package:music_player/utils/color_utils.dart';
import 'package:music_player/utils/constants/application_paths.dart';
import 'package:provider/provider.dart';

class TagsPageProvider extends ChangeNotifier {
  final TrackTagsService tagsService;

  List<TrackTag> _tags = [];
  Map<String, List<TrackTag>> _tracksTags = {};

  TagsPageProvider({ required this.tagsService });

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

class TagsPage extends StatefulWidget {
  const TagsPage({super.key});

  @override
  State<TagsPage> createState() => _TagsPage();
}

enum TagBarState {
  main,
  creation,
  edition,
  selection,
}

class _TagsPage extends State<TagsPage> {
  TagBarState _tagBarState = TagBarState.main;
  final List<String> _selectedTags = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TagsPageProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TagsPageProvider>();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Builder(builder: (context) {
              switch (_tagBarState) {
                case TagBarState.main:
                  return TagMainBar(
                    onCreate: () {
                      setState(() {
                        _tagBarState = TagBarState.creation;
                      });
                    }
                  );
                case TagBarState.creation:
                  return LabelEditor(
                    onConfirm: (name, color) async {
                      final String colorCode = ColorUtils.colorToHexadecimal(color);
                      await state.createTag(TrackTag(name: name, color: colorCode));
                      if (!mounted) return;

                      setState(() {
                        _tagBarState = TagBarState.main;
                      });
                    },
                    onCancel: () {
                      setState(() {
                        _tagBarState = TagBarState.main;
                      });
                    },
                    hint: 'Tag name',
                  );
                case TagBarState.edition:
                  return LabelEditor(
                    onConfirm: (name, color) {
                      final String colorCode = ColorUtils.colorToHexadecimal(color);
                      state.editTag(TrackTag(name: _selectedTags.first, color: ''), TrackTag(name: name, color: colorCode));
                      
                      setState(() {
                        _tagBarState = TagBarState.main;
                        _selectedTags.clear();
                      });
                    },
                    onCancel: () {
                      setState(() {
                        _tagBarState = TagBarState.main;
                        _selectedTags.clear();
                      });
                    },
                    name: _selectedTags.first,
                    color: ColorUtils.hexadecimalToColor(state.tags.firstWhere((tag) => tag.name == _selectedTags.first).color),
                    hint: 'Tag name',
                  );
                case TagBarState.selection:
                  return TagSelection(
                    selectedTagsCount: _selectedTags.length,
                    onAssign: () async {
                      final selectedTagObjects = _selectedTags.map((name) => state.tags.firstWhere((tag) => tag.name == name));
                      final initiallySelectedTracks = <String>{};

                      if (selectedTagObjects.length == 1) {
                        final tagName = selectedTagObjects.single.name;

                        for (final entry in state.tracksTags.entries) {
                          if (entry.value.any((tag) => tag.name == tagName)) {
                            initiallySelectedTracks.add(entry.key);
                          }
                        }
                      }

                      Set<String>? selectedTracks;

                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                              title: Text('Select tracks'),
                            ),
                            body: SafeArea(
                              child: TrackSelector(
                                path: ApplicationPaths.musicDirectory,
                                initiallySelectedTracks: initiallySelectedTracks,
                                onConfirm: (tracks) {
                                  selectedTracks = tracks;
                                  Navigator.of(context).pop();
                                },
                                onCancel: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ),
                          ),
                        ),
                      );

                      if (selectedTracks == null || !mounted) {
                        return;
                      }

                      if (selectedTagObjects.length == 1) {
                        await state.setTagTracks(selectedTagObjects.single, selectedTracks!);
                      } else {
                        await state.addTagsToTracks(selectedTracks!.toList(), selectedTagObjects.toList());
                      }

                      setState(() {
                        _selectedTags.clear();
                        _tagBarState = TagBarState.main;
                      });
                    },
                    onDelete: () {
                      state.removeTags(_selectedTags.map((tag) => TrackTag(name: tag, color: '')).toList());

                      setState(() {
                        _selectedTags.clear();
                        _tagBarState = TagBarState.main;
                      });
                    },
                    onEdit: () {
                      setState(() {
                        _tagBarState = TagBarState.edition;
                      });
                    },
                  );
              }
            })
          ),
          Expanded(
            child: TagSelectionView(
              tags: state.tags,
              selectedTags: _selectedTags.toSet(),
              onToggle: (tagName) {
                setState(() {
                  if (!_selectedTags.remove(tagName)) {
                    _selectedTags.add(tagName);
                  }

                  _tagBarState = _selectedTags.isNotEmpty ? TagBarState.selection : TagBarState.main;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}