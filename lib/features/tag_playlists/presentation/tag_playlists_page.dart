import 'package:flutter/material.dart';
import 'package:music_player/core/permission_service/domain/permission_service.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/features/tag_playlists/presentation/tag_filtering_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/track_list_view.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_context_extension.dart';
import 'package:music_player/shared/widgets/label/label_editor.dart';
import 'package:music_player/shared/widgets/tag/tag_selection_view.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:music_player/utils/color_utils.dart';
import 'package:music_player/utils/storage/application_files.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

class TagPlaylistsPage extends StatefulWidget {
  const TagPlaylistsPage({super.key});

  @override
  State<TagPlaylistsPage> createState() => _TagPlaylistsPageState();
}

class _TagPlaylistsPageState extends State<TagPlaylistsPage> {
  static const double _minFilterHeight = 100.0;
  static const double _minTrackListHeight = 150.0;

  Set<TrackTag> _tags = {};
  Set<TagPlaylist> _tagPlaylists = {};

  Set<String> _selectedTags = {};
  TagMatchMode _selectedMatchMode = TagMatchMode.all;
  String? _activePlaylist;

  bool _isCreatingTagPlaylist = false;
  bool _isEditingTagPlaylist = false;

  double _filterPanelHeight = 220.0;

  bool _isLoading = true;
  Object? _error;

  TagFilteringController? _filterController;
  InfiniteScrollHandler? _pagination;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  void dispose() {
    _filterController?.removeListener(_onFilterControllerChanged);
    _filterController?.dispose();
    _pagination?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filterController = _filterController;

    final tracks = filterController?.tracks ?? [];
    final matchingPaths = filterController?.matchingPaths ?? [];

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
                                items: _tagPlaylists.map((tagPlaylist) {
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
                                onChanged: _isLoading
                                  ? null
                                  : (tagPlaylistName) {
                                      if (tagPlaylistName == null) return;
          
                                      final tagPlaylist = _getTagPlaylistFromName(tagPlaylistName);
          
                                      setState(() {
                                        _selectedTags = Set.from(tagPlaylist.filter.tags);
                                        _selectedMatchMode = tagPlaylist.filter.mode;
                                        _activePlaylist = tagPlaylistName;
                                      });
          
                                      _applyCurrentFilter();
                                    },
                              ),
                            ),
                            if (_activePlaylist != null) ...[
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  _removeTagPlaylist(_activePlaylist!);
                                },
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
                        onPressed: _isLoading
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
                          onConfirm: (name, color) async {
                            final bool success;
                            if (_isCreatingTagPlaylist) {
                              success = await _createTagPlaylist(
                                name,
                                color,
                                TagFilter(
                                  tags: Set<String>.unmodifiable(_selectedTags),
                                  mode: _selectedMatchMode,
                                ),
                              );
                            } else {
                              success = await _editTagPlaylist(
                                _activePlaylist!,
                                name,
                                color,
                                TagFilter(
                                  tags: Set<String>.unmodifiable(_selectedTags),
                                  mode: _selectedMatchMode,
                                ),
                              );
                            }
          
                            if (!success || !mounted) return false;
          
                            setState(() {
                              _isCreatingTagPlaylist = false;
                              _isEditingTagPlaylist = false;
                            });

                            return true;
                          },
                          onCancel: () {
                            setState(() {
                              if (_isEditingTagPlaylist) {
                                final tagPlaylist = _getTagPlaylistFromName(_activePlaylist!);
          
                                _selectedTags = Set.from(tagPlaylist.filter.tags);
                                _selectedMatchMode = tagPlaylist.filter.mode;
                              }
          
                              _isCreatingTagPlaylist = false;
                              _isEditingTagPlaylist = false;
                            });
                          },
                          name: _isEditingTagPlaylist ? _activePlaylist! : null,
                          color: _isEditingTagPlaylist
                            ? ColorUtils.hexadecimalToColor(_getTagPlaylistFromName(_activePlaylist!).color)
                            : null,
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
                        onSelectionChanged: _isLoading
                          ? null
                          : (selection) {
                              setState(() {
                                _selectedMatchMode = selection.first;
        
                                if (!_isEditingTagPlaylist) {
                                  _activePlaylist = null;
                                }
                              });
        
                              _applyCurrentFilter();
                            },
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _isLoading || (_selectedTags.isEmpty && _selectedMatchMode == TagMatchMode.all) ? null : _clearFilters,
                      icon: const Icon(Icons.clear),
                      label: const Text('Clear filters'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: filterHeight,
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                    ? const SizedBox.shrink()
                    : TagSelectionView(
                        tags: _tags,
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
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                    ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Could not load tracks: $_error'),
                            const SizedBox(height: ApplicationDimensions.spacingSmall),
                            FilledButton(
                              onPressed: _loadData,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                    : filterController == null
                      ? const SizedBox.shrink()
                      : matchingPaths.isEmpty
                        ? const Center(
                          child: Text(
                            'No tracks match the selected tags.',
                          ),
                        )
                        : CustomScrollView(
                          controller: _pagination!.scrollController,
                          slivers: [
                            TrackListView(
                              tracks: tracks,
                              onTrackTap: (track, tracks) => context.openTrackPlayer(tracks),
                            ),
                            if (filterController.error != null)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                                  child: Column(
                                    children: [
                                      Text(
                                        'Could not load tracks: '
                                        '${filterController.error}',
                                      ),
                                      const SizedBox(height: ApplicationDimensions.spacingSmall),
                                      FilledButton(
                                        onPressed: filterController.isLoading
                                          ? null
                                          : filterController.loadNextBatch,
                                        child: const Text('Retry'),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else if (filterController.isLoading)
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

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final permissionService = context.read<PermissionService>();
      final trackRepository = context.read<TrackRepository>();
      final trackLoader = context.read<TrackLoader>();
      final trackTagsService = context.read<TrackTagsService>();
      final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();

      await permissionService.request(Permission.audio);

      final results = await Future.wait([
        trackTagsService.getTags(),
        tagPlaylistsRepository.getTagPlaylists(),
        trackRepository.getTracks(ApplicationFiles.musicDirectory),
        trackTagsService.getTracksTags(),
      ]);

      final tags = results[0] as Set<TrackTag>;
      final tagPlaylists = results[1] as Set<TagPlaylist>;
      final paths = results[2] as Set<String>;
      final tracksTags = results[3] as Map<String, Set<TrackTag>>;

      if (!mounted) return;

      final controller = TagFilteringController(
        trackLoader: trackLoader,
        settingsServiceController: context.read<SettingsServiceController>(),
        trackPaths: paths,
        tracksTags: tracksTags,
      );

      final pagination = InfiniteScrollHandler(
        isLoading: () => controller.isLoading,
        hasMore: () => controller.hasMore,
        error: () => controller.error,
        loadNextBatch: controller.loadNextBatch,
      );

      controller.addListener(_onFilterControllerChanged);

      _filterController?.removeListener(_onFilterControllerChanged);
      _filterController?.dispose();
      _pagination?.dispose();

      setState(() {
        _tags = tags;
        _tagPlaylists = tagPlaylists;

        _selectedTags.removeWhere((name) => !tags.any((tag) => tag.name == name));

        _filterController = controller;
        _pagination = pagination;

        _isLoading = false;
      });

      await _applyCurrentFilter();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _onFilterControllerChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _applyCurrentFilter() async {
    final controller = _filterController;
    if (controller == null) return;

    final filter = TagFilter(
      tags: Set<String>.of(_selectedTags),
      mode: _selectedMatchMode,
    );

    await controller.applyFilter(filter);
    if (!mounted) return;

    await _pagination?.loadUntilScrollable();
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

    _applyCurrentFilter();
  }

  TagPlaylist _getTagPlaylistFromName(String name) {
    return _tagPlaylists.firstWhere((tagPlaylist) => tagPlaylist.name == name);
  }

  Future<bool> _createTagPlaylist(String name, Color color, TagFilter filter) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playlist name cannot be empty.')),
      );
      return false;
    }

    if (_tagPlaylists.any((tagPlaylist) => tagPlaylist.name == normalizedName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A playlist with this name already exists.'),
        ),
      );
      return false;
    }

    if (_selectedTags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one tag to create a playlist.'),
        ),
      );
      return false;
    }

    final tagPlaylist = TagPlaylist(
      name: normalizedName,
      color: ColorUtils.colorToHexadecimal(color),
      filter: filter,
    );

    final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();
    await tagPlaylistsRepository.createTagPlaylist(tagPlaylist);

    if (!mounted) return false;

    final updatedTagPlaylists = await tagPlaylistsRepository.getTagPlaylists();

    if (!mounted) return false;

    setState(() {
      _activePlaylist = tagPlaylist.name;
      _tagPlaylists = updatedTagPlaylists;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Playlist "${tagPlaylist.name}" created.')),
    );

    return true;
  }

  Future<bool> _editTagPlaylist(String name, String newName, Color newColor, TagFilter newFilter) async {
    final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();
    final normalizedName = newName.trim();

    if (normalizedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playlist name cannot be empty.')),
      );
      return false;
    }

    if (_tagPlaylists.any((tagPlaylist) => tagPlaylist.name == normalizedName && tagPlaylist.name != name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A playlist with this name already exists.'),
        ),
      );
      return false;
    }

    await tagPlaylistsRepository.editTagPlaylist(
      name,
      TagPlaylist(
        name: normalizedName,
        color: ColorUtils.colorToHexadecimal(newColor),
        filter: newFilter,
      ),
    );

    if (!mounted) return false;

    final updatedTagPlaylists = await tagPlaylistsRepository.getTagPlaylists();

    if (!mounted) return false;

    setState(() {
      _tagPlaylists = updatedTagPlaylists;
      _activePlaylist = normalizedName;
    });

    return true;
  }

  Future<void> _removeTagPlaylist(String name) async {
    final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();
    await tagPlaylistsRepository.removeTagPlaylist(name);

    if (!mounted) return;

    final updatedTagPlaylists = await tagPlaylistsRepository.getTagPlaylists();

    if (!mounted) return;

    setState(() {
      _activePlaylist = null;
      _tagPlaylists = updatedTagPlaylists;
    });

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Playlist $name removed.')));
  }

  void _clearFilters() {
    setState(() {
      _selectedTags.clear();
      _selectedMatchMode = TagMatchMode.all;
      _activePlaylist = null;
    });

    _applyCurrentFilter();
  }
}