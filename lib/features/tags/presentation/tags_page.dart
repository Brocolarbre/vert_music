import 'package:flutter/material.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/features/tags/domain/tag.dart';
import 'package:vert_music/features/tags/presentation/tag_bar_state.dart';
import 'package:vert_music/features/tags/presentation/tags_page_controller.dart';
import 'package:vert_music/features/browser/presentation/track_selector.dart';
import 'package:vert_music/shared/widgets/label_editor.dart';
import 'package:vert_music/features/tags/presentation/tag_main_bar.dart';
import 'package:vert_music/features/tags/presentation/tag_selection_bar.dart';
import 'package:vert_music/shared/widgets/tab_pop_scope.dart';
import 'package:vert_music/shared/widgets/tag_selection_view.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/core/utils/color_converter.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';

class TagsPage extends StatefulWidget {
  const TagsPage({super.key});

  @override
  State<TagsPage> createState() => _TagsPage();
}

class _TagsPage extends State<TagsPage> with AutomaticKeepAliveClientMixin {
  TagBarState _tagBarState = TagBarState.main;
  final Set<String> _selectedTags = {};

  @override
  void initState() {
    super.initState();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TagsPageController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final t = Translations.of(context);
    final tagsPageController = context.watch<TagsPageController>();

    return TabPopScope(
      tabIndex: 4,
      canPop: _tagBarState == TagBarState.main,
      onBack: () => setState(() {
        _selectedTags.clear();
        _tagBarState = TagBarState.main;
      }),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(ApplicationDimensions.spacingSmall),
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
                        final String colorCode = ColorConverter.colorToHexadecimal(color);
                        await tagsPageController.createTag(Tag(name: name, color: colorCode));
                        if (!mounted) return false;
      
                        setState(() {
                          _tagBarState = TagBarState.main;
                        });
      
                        return true;
                      },
                      onCancel: () {
                        setState(() {
                          _tagBarState = TagBarState.main;
                        });
                      },
                      hint: t.tagName,
                    );
                  case TagBarState.edition:
                    return LabelEditor(
                      onConfirm: (name, color) async {
                        final String colorCode = ColorConverter.colorToHexadecimal(color);
                        await tagsPageController.editTag(_selectedTags.first, Tag(name: name, color: colorCode));
                        
                        setState(() {
                          _tagBarState = TagBarState.main;
                          _selectedTags.clear();
                        });
      
                        return true;
                      },
                      onCancel: () {
                        setState(() {
                          _tagBarState = TagBarState.main;
                          _selectedTags.clear();
                        });
                      },
                      name: _selectedTags.first,
                      color: ColorConverter.hexadecimalToColor(tagsPageController.tags.firstWhere((tag) => tag.name == _selectedTags.first).color),
                      hint: t.tagName,
                    );
                  case TagBarState.selection:
                    return TagSelectionBar(
                      selectedTagsCount: _selectedTags.length,
                      onAssign: () async {
                        final selectedTagObjects = _selectedTags.map((name) => tagsPageController.tags.firstWhere((tag) => tag.name == name));
                        final initiallySelectedTracks = <String>{};
      
                        if (selectedTagObjects.length == 1) {
                          final tagName = selectedTagObjects.single.name;
      
                          for (final entry in tagsPageController.tracksTags.entries) {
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
                                title: Text(t.selectTracks),
                              ),
                              body: SafeArea(
                                child: TrackSelector(
                                  path: context.read<MusicDirectoryProvider>().getMusicDirectory(),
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
                          await tagsPageController.setTagTracks(selectedTagObjects.single.name, selectedTracks!);
                        } else {
                          await tagsPageController.addTagsToTracks(selectedTagObjects.map((tag) => tag.name).toSet(), selectedTracks!);
                        }
      
                        if (!mounted) return;
      
                        setState(() {
                          _selectedTags.clear();
                          _tagBarState = TagBarState.main;
                        });
                      },
                      onDelete: () {
                        tagsPageController.removeTags(_selectedTags);
      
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
                tags: tagsPageController.tags,
                selectedTags: _selectedTags,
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
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}