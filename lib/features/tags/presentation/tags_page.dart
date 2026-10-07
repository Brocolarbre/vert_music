import 'dart:async';
import 'package:flutter/material.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/features/tags/presentation/tag_edition_bar.dart';
import 'package:music_player/features/tags/presentation/tag_main_bar.dart';
import 'package:music_player/features/tags/presentation/tag_selection_bar.dart';
import 'package:music_player/shared/widgets/tag_item.dart';
import 'package:music_player/utils/color_utils.dart';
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

  Future<void> assignTags(List<String> tracks, List<TrackTag> tags) async {
    for (var track in tracks) {
      for (var tag in tags) {
        await tagsService.addTrackTag(track, tag.name);
      }
    }
    _tracksTags = await tagsService.getTracksTags();

    notifyListeners();
  }
}

class TagsPage extends StatefulWidget {
  const TagsPage({super.key});

  @override
  State<StatefulWidget> createState() => _TagsPage();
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
                  return TagEdition(
                    onConfirm: (name, color) async {
                      final String colorCode = ColorUtils.colorToHexadecimal(color);
                      await state.createTag(TrackTag(name: name, color: colorCode));
                      if (!mounted) {
                        return;
                      }
                      setState(() {
                        _tagBarState = TagBarState.main;
                      });
                    },
                    onCancel: () {
                      setState(() {
                        _tagBarState = TagBarState.main;
                      });
                    },
                  );
                case TagBarState.edition:
                  return TagEdition(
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
                    color: Color(int.parse(state.tags.firstWhere((tag) => tag.name == _selectedTags.first).color.substring(1, 7), radix: 16) + 0xFF000000),
                  );
                case TagBarState.selection:
                  return TagSelection(
                    selectedTagsCount: _selectedTags.length,
                    onAssign: () async {
                      final selectedTracks = await Navigator.of(context).push<List<String>>(
                        MaterialPageRoute(
                          builder: (_) => Placeholder(),
                        ),
                      );

                      state.assignTags(selectedTracks ?? [], _selectedTags.map((selectedTag) => state.tags.firstWhere((tag) => tag.name == selectedTag)).toList());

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
            child: Align(
              alignment: Alignment.topLeft,
              child: SingleChildScrollView(
                child: Wrap(
                  children: state.tags.map((tag) => Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: TagItem(tag: tag, selected: _selectedTags.contains(tag.name), onTap: () {
                      setState(() {
                        if (_selectedTags.contains(tag.name)) {
                          _selectedTags.remove(tag.name);
                        } else {
                          _selectedTags.add(tag.name);
                        }

                        _tagBarState = _selectedTags.isNotEmpty ? TagBarState.selection : TagBarState.main;
                      });
                    }),
                  )).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}