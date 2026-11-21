import 'package:flutter/material.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/tag_playlists/domain/tag_filter.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_repository.dart';
import 'package:music_player/features/tag_playlists/domain/use_cases/create_tag_playlist_use_case.dart';
import 'package:music_player/features/tag_playlists/domain/use_cases/edit_tag_playlist_use_case.dart';
import 'package:music_player/features/tag_playlists/presentation/tag_playlists_controller.dart';
import 'package:music_player/features/browser/presentation/collection/track_list_view.dart';
import 'package:music_player/features/player/presentation/player_context_extension.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';
import 'package:music_player/shared/widgets/label_editor.dart';
import 'package:music_player/shared/widgets/tag_selection_view.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/core/utils/color.dart';
import 'package:provider/provider.dart';

class TagPlaylistsPage extends StatelessWidget {
  const TagPlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tagPlaylistRepository = context.read<TagPlaylistRepository>();

    return ChangeNotifierProvider(
      create: (context) => TagPlaylistsController(
        permissionService: context.read<PermissionService>(),
        loaderService: context.read<LoaderService>(),
        libraryRepository: context.read<LibraryRepository>(),
        tagRepository: context.read<TagRepository>(),
        tagPlaylistRepository: tagPlaylistRepository,
        settingsController: context.read<SettingsController>(),
        createTagPlaylistUseCase: CreateTagPlaylistUseCase(tagPlaylistRepository),
        editTagPlaylistUseCase: EditTagPlaylistUseCase(tagPlaylistRepository),
      ),
      child: const _TagPlaylistsPageView(),
    );
  }
}

class _TagPlaylistsPageView extends StatefulWidget {
  const _TagPlaylistsPageView();

  @override
  State<_TagPlaylistsPageView> createState() => _TagPlaylistsPageViewState();
}

class _TagPlaylistsPageViewState extends State<_TagPlaylistsPageView> {
  static const double _minFilterHeight = 100.0;
  static const double _minTrackListHeight = 150.0;

  Set<String> _selectedTags = {};
  TagMatchMode _selectedMatchMode = TagMatchMode.all;
  String? _activePlaylist;

  bool _isCreatingTagPlaylist = false;
  bool _isEditingTagPlaylist = false;

  double _filterPanelHeight = 220.0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TagPlaylistsController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final tagPlaylistsController = context.watch<TagPlaylistsController>();

    final tracks = tagPlaylistsController.tagFilteringController?.tracks ?? [];
    final matchingPaths = tagPlaylistsController.tagFilteringController?.matchingPaths ?? [];

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;

          const splitterHeight = 20.0;
          final maxFilterHeight = (availableHeight - _minTrackListHeight - splitterHeight).clamp(_minFilterHeight, double.infinity);

          final filterHeight = _filterPanelHeight.clamp(_minFilterHeight, maxFilterHeight);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingSmall, vertical: ApplicationDimensions.spacingExtraSmall),
                child: Row(
                  children: [
                    if (!_isCreatingTagPlaylist && !_isEditingTagPlaylist) ...[
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              child: DropdownButton<String>(
                                borderRadius: BorderRadius.circular(ApplicationDimensions.radiusMedium),
                                isExpanded: true,
                                hint: const Text('Select a playlist'),
                                value: _activePlaylist,
                                items: tagPlaylistsController.tagPlaylists.map((tagPlaylist) {
                                  return DropdownMenuItem<String>(
                                    value: tagPlaylist.name,
                                    child: Row(
                                      children: [
                                        Container(
                                          width: ApplicationDimensions.iconExtraSmall,
                                          height: ApplicationDimensions.iconExtraSmall,
                                          decoration: BoxDecoration(
                                            color: ColorUtils.hexadecimalToColor(tagPlaylist.color),
                                            borderRadius: BorderRadius.circular(ApplicationDimensions.radiusExtraSmall),
                                          ),
                                        ),
                                        const SizedBox(width: ApplicationDimensions.spacingSmall),
                                        Expanded(
                                          child: Text(
                                            tagPlaylist.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                                onChanged: tagPlaylistsController.isLoading
                                  ? null
                                  : (tagPlaylistName) {
                                      if (tagPlaylistName == null) return;
          
                                      final tagPlaylist = tagPlaylistsController.getTagPlaylistByName(tagPlaylistName);
          
                                      setState(() {
                                        _selectedTags = Set.from(tagPlaylist.filter.tags);
                                        _selectedMatchMode = tagPlaylist.filter.mode;
                                        _activePlaylist = tagPlaylistName;
                                      });
          
                                      tagPlaylistsController.applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
                                    },
                              ),
                            ),
                            if (_activePlaylist != null) ...[
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: _removeTagPlaylist,
                                icon: const Icon(Icons.delete),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  setState(() {
                                    _isEditingTagPlaylist = true;
                                  });
                                },
                                icon: const Icon(Icons.edit),
                              ),
                            ],
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: tagPlaylistsController.isLoading
                          ? null
                          : () {
                              setState(() {
                                _isCreatingTagPlaylist = true;
                              });
                            },
                        child: const Text('Create playlist'),
                      ),
                    ] else
                      Expanded(
                        child: LabelEditor(
                          onConfirm: _saveTagPlaylist,
                          onCancel: () {
                            setState(() {
                              if (_isEditingTagPlaylist) {
                                final tagPlaylist = tagPlaylistsController.getTagPlaylistByName(_activePlaylist!);
          
                                _selectedTags = Set.from(tagPlaylist.filter.tags);
                                _selectedMatchMode = tagPlaylist.filter.mode;
                              }
          
                              _isCreatingTagPlaylist = false;
                              _isEditingTagPlaylist = false;
                            });
                          },
                          name: _isEditingTagPlaylist ? _activePlaylist! : null,
                          color: _isEditingTagPlaylist ? ColorUtils.hexadecimalToColor(tagPlaylistsController.getTagPlaylistByName(_activePlaylist!).color) : null,
                          hint: 'Tag playlist name',
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: ApplicationDimensions.spacingSmall),
                child: Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<TagMatchMode>(
                        segments: const [
                          ButtonSegment(
                            value: TagMatchMode.all,
                            label: Text('All tags'),
                            icon: Icon(Icons.filter_list),
                          ),
                          ButtonSegment(
                            value: TagMatchMode.any,
                            label: Text('Any tag'),
                            icon: Icon(Icons.filter_alt),
                          ),
                        ],
                        selected: {_selectedMatchMode},
                        onSelectionChanged: tagPlaylistsController.isLoading
                          ? null
                          : (selection) {
                              setState(() {
                                _selectedMatchMode = selection.first;
        
                                if (!_isEditingTagPlaylist) {
                                  _activePlaylist = null;
                                }
                              });
        
                              tagPlaylistsController.applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
                            },
                      ),
                    ),
                    TextButton.icon(
                      onPressed: tagPlaylistsController.isLoading || (_selectedTags.isEmpty && _selectedMatchMode == TagMatchMode.all) ? null : _clearFilters,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear filters'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: filterHeight,
                child: tagPlaylistsController.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tagPlaylistsController.error != null
                    ? const SizedBox.shrink()
                    : TagSelectionView(
                        tags: tagPlaylistsController.tags,
                        selectedTags: _selectedTags,
                        onToggle: _toggleTag,
                      ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragUpdate: (details) {
                  setState(() {
                    _filterPanelHeight = (filterHeight + details.delta.dy).clamp(_minFilterHeight, maxFilterHeight);
                  });
                },
                child: SizedBox(
                  width: double.infinity,
                  height: splitterHeight,
                  child: Center(
                    child: Container(
                      width: 45.0,
                      height: 6.0,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(ApplicationDimensions.radiusSmall),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: tagPlaylistsController.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : tagPlaylistsController.error != null
                    ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Could not load tracks: ${tagPlaylistsController.error}'),
                            const SizedBox(height: ApplicationDimensions.spacingSmall),
                            FilledButton(
                              onPressed: tagPlaylistsController.load,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                    : tagPlaylistsController.tagFilteringController == null
                      ? const SizedBox.shrink()
                      : matchingPaths.isEmpty
                        ? const Center(
                          child: Text(
                            'No tracks match the selected tags.',
                          ),
                        )
                        : CustomScrollView(
                          controller: tagPlaylistsController.pagination!.scrollController,
                          slivers: [
                            TrackListView(
                              tracks: tracks,
                              onTrackTap: (track, tracks) => context.openTrackPlayer(tracks),
                            ),
                            if (tagPlaylistsController.tagFilteringController?.error != null)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Could not load tracks: '
                                        '${tagPlaylistsController.tagFilteringController?.error}',
                                      ),
                                      const SizedBox(height: ApplicationDimensions.spacingSmall),
                                      FilledButton(
                                        onPressed: tagPlaylistsController.tagFilteringController!.isLoading
                                          ? null
                                          : tagPlaylistsController.tagFilteringController?.loadNextBatch,
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else if (tagPlaylistsController.tagFilteringController!.isLoading)
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                ),
                              ),
                          ],
                        ),
              ),
            ],
          );
        }
      ),
    );
  }

  void _toggleTag(String tagName) {
    setState(() {
      if (!_selectedTags.remove(tagName)) {
        _selectedTags.add(tagName);
      }

      if (!_isEditingTagPlaylist) {
        _activePlaylist = null;
      }
    });

    context.read<TagPlaylistsController>().applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
  }

  void _clearFilters() {
    setState(() {
      _selectedTags.clear();
      _selectedMatchMode = TagMatchMode.all;
      _activePlaylist = null;
    });

    context.read<TagPlaylistsController>().applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
  }

  Future<bool> _saveTagPlaylist(String name, Color color) async {
    if (!_isCreatingTagPlaylist && _activePlaylist == null) return false;

    final tagPlaylistsController = context.read<TagPlaylistsController>();
    final tagPlaylist = TagPlaylist(name: name, color: ColorUtils.colorToHexadecimal(color), filter: TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));

    final success = _isCreatingTagPlaylist ? await tagPlaylistsController.createTagPlaylist(tagPlaylist) : await tagPlaylistsController.editTagPlaylist(_activePlaylist!, tagPlaylist);
    if (!mounted) return false;

    if (!success) {
      _displaySnackBar(tagPlaylistsController.error.toString());
      return false;
    }

    _displaySnackBar(_isCreatingTagPlaylist ? 'Tag playlist "$name" created.' : 'Tag playlist "$name" edited.');

    setState(() {
      if (!_isCreatingTagPlaylist) {
        _activePlaylist = name;
      }
      
      _isCreatingTagPlaylist = false;
      _isEditingTagPlaylist = false;
    });

    return true;
  }

  Future<bool> _removeTagPlaylist() async {
    if (_activePlaylist == null) return false;

    final tagPlaylistsController = context.read<TagPlaylistsController>();

    final success = await tagPlaylistsController.removeTagPlaylist(_activePlaylist!);
    if (!mounted) return false;

    if (!success) {
      _displaySnackBar(tagPlaylistsController.error.toString());
      return false;
    }

    _displaySnackBar('Tag playlist "${_activePlaylist!}" removed.');

    setState(() {
      _activePlaylist = null;
    });
    
    return true;
  }

  void _displaySnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}