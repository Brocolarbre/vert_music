import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_section.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:vert_music/features/dynamic_playlists/domain/exceptions/dynamic_playlist_exceptions.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/dynamic_playlists/domain/tag_filter.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:vert_music/features/dynamic_playlists/domain/use_cases/create_dynamic_playlist_use_case.dart';
import 'package:vert_music/features/dynamic_playlists/domain/use_cases/edit_dynamic_playlist_use_case.dart';
import 'package:vert_music/features/dynamic_playlists/presentation/dynamic_playlists_controller.dart';
import 'package:vert_music/features/player/presentation/overlay/player_context_extension.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';
import 'package:vert_music/shared/widgets/label_editor.dart';
import 'package:vert_music/shared/widgets/tab_pop_scope.dart';
import 'package:vert_music/shared/widgets/tag_selection_view.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/core/utils/color_converter.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';

class DynamicPlaylistsPage extends StatelessWidget {
  const DynamicPlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final dynamicPlaylistRepository = context.read<DynamicPlaylistRepository>();

    return ChangeNotifierProvider(
      create: (context) => DynamicPlaylistsController(
        permissionService: context.read<PermissionService>(),
        loaderService: context.read<LoaderService>(),
        libraryRepository: context.read<LibraryRepository>(),
        tagRepository: context.read<TagRepository>(),
        dynamicPlaylistRepository: dynamicPlaylistRepository,
        metadataRepository: context.read<MetadataRepository>(),
        trackSortingRepository: context.read<TrackSortingRepository>(),
        settingsController: context.read<SettingsController>(),
        musicDirectoryProvider: context.read<MusicDirectoryProvider>(),
        createDynamicPlaylistUseCase: CreateDynamicPlaylistUseCase(dynamicPlaylistRepository),
        editDynamicPlaylistUseCase: EditDynamicPlaylistUseCase(dynamicPlaylistRepository),
      ),
      child: const _DynamicPlaylistsPageView(),
    );
  }
}

class _DynamicPlaylistsPageView extends StatefulWidget {
  const _DynamicPlaylistsPageView();

  @override
  State<_DynamicPlaylistsPageView> createState() => _DynamicPlaylistsPageViewState();
}

class _DynamicPlaylistsPageViewState extends State<_DynamicPlaylistsPageView> with AutomaticKeepAliveClientMixin {
  static const double _minFilterHeight = 100.0;
  static const double _minTrackListHeight = 150.0;

  Set<String> _selectedTags = {};
  TagMatchMode _selectedMatchMode = TagMatchMode.all;
  String? _activePlaylist;

  bool _isCreatingDynamicPlaylist = false;
  bool _isEditingDynamicPlaylist = false;

  double _filterPanelHeight = 220.0;

  StreamSubscription<void>? _tagSubscription;

  @override
  void initState() {
    super.initState();

    _tagSubscription = context.read<TagRepository>().changes.listen((_) => _onTagsChanged());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final dynamicPlaylistsController = context.read<DynamicPlaylistsController>();

      await dynamicPlaylistsController.load();
      if (!mounted) return;
      
      await dynamicPlaylistsController.applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
    });
  }

  @override void dispose() {
    _tagSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final dynamicPlaylistsController = context.watch<DynamicPlaylistsController>();
    final playerOverlayController = context.watch<PlayerOverlayController>();
    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );
    final t = Translations.of(context);

    return TabPopScope(
      tabIndex: 3,
      canPop: !_isCreatingDynamicPlaylist && !_isEditingDynamicPlaylist,
      onBack: _cancelEditor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableHeight = constraints.maxHeight;
      
            const splitterHeight = 20.0;
            final maxFilterHeight = (availableHeight - _minTrackListHeight - splitterHeight).clamp(_minFilterHeight, double.infinity);
      
            final filterHeight = _filterPanelHeight.clamp(_minFilterHeight, maxFilterHeight);
      
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ApplicationDimensions.spacingSmall,
                    vertical: ApplicationDimensions.spacingExtraSmall,
                  ),
                  child: Row(
                    children: [
                      if (!_isCreatingDynamicPlaylist && !_isEditingDynamicPlaylist) ...[
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: DropdownButton<String>(
                                  borderRadius: BorderRadius.circular(
                                    ApplicationDimensions.radiusMedium,
                                  ),
                                  isExpanded: true,
                                  hint: Text(t.select),
                                  value: _activePlaylist,
                                  items: dynamicPlaylistsController.dynamicPlaylists.map((dynamicPlaylist) {
                                    return DropdownMenuItem<String>(
                                      value: dynamicPlaylist.name,
                                      child: Row(
                                        children: [
                                          Container(
                                            width: ApplicationDimensions.iconExtraSmall,
                                            height: ApplicationDimensions.iconExtraSmall,
                                            decoration: BoxDecoration(
                                              color: ColorConverter.hexadecimalToColor(dynamicPlaylist.color),
                                              borderRadius: BorderRadius.circular(ApplicationDimensions.radiusExtraSmall),
                                            ),
                                          ),
                                          const SizedBox(width: ApplicationDimensions.spacingSmall),
                                          Expanded(
                                            child: Text(
                                              dynamicPlaylist.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: dynamicPlaylistsController.isLoading
                                      ? null
                                      : (dynamicPlaylistName) {
                                          if (dynamicPlaylistName == null) return;
      
                                          final dynamicPlaylist = dynamicPlaylistsController.getDynamicPlaylistByName(dynamicPlaylistName);
      
                                          setState(() {
                                            _selectedTags = Set.from(dynamicPlaylist.filter.tags);
                                            _selectedMatchMode = dynamicPlaylist.filter.mode;
                                            _activePlaylist = dynamicPlaylistName;
                                          });
      
                                          dynamicPlaylistsController.applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
                                        },
                                ),
                              ),
                              if (_activePlaylist != null) ...[
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: _removeDynamicPlaylist,
                                  icon: const Icon(Icons.delete),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    setState(() {
                                      _isEditingDynamicPlaylist = true;
                                    });
                                  },
                                  icon: const Icon(Icons.edit),
                                ),
                              ],
                            ],
                          ),
                        ),
                        FilledButton(
                          onPressed: dynamicPlaylistsController.isLoading
                              ? null
                              : () {
                                  setState(() {
                                    _isCreatingDynamicPlaylist = true;
                                  });
                                },
                          child: Text('+'),
                        ),
                      ] else
                        Expanded(
                          child: LabelEditor(
                            onConfirm: _saveDynamicPlaylist,
                            onCancel: _cancelEditor,
                            name: _isEditingDynamicPlaylist ? _activePlaylist! : null,
                            color: _isEditingDynamicPlaylist ? ColorConverter.hexadecimalToColor(dynamicPlaylistsController.getDynamicPlaylistByName(_activePlaylist!).color) : null,
                            hint: t.dynamicPlaylistName,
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
                          segments: [
                            ButtonSegment(
                              value: TagMatchMode.all,
                              label: Text(t.allTags),
                              icon: Icon(Icons.filter_list),
                            ),
                            ButtonSegment(
                              value: TagMatchMode.any,
                              label: Text(t.anyTag),
                              icon: Icon(Icons.filter_alt),
                            ),
                          ],
                          selected: {_selectedMatchMode},
                          onSelectionChanged: dynamicPlaylistsController.isLoading
                              ? null
                              : (selection) {
                                  setState(() {
                                    _selectedMatchMode = selection.first;
      
                                    if (!_isEditingDynamicPlaylist) {
                                      _activePlaylist = null;
                                    }
                                  });
      
                                  dynamicPlaylistsController.applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
                                },
                        ),
                      ),
                      TextButton.icon(
                        onPressed: dynamicPlaylistsController.isLoading || (_selectedTags.isEmpty && _selectedMatchMode == TagMatchMode.all) ? null : _clearFilters,
                        icon: const Icon(Icons.clear),
                        label: Text(t.clear),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: filterHeight,
                  child: dynamicPlaylistsController.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : dynamicPlaylistsController.error != null
                      ? const SizedBox.shrink()
                      : TagSelectionView(
                          tags: dynamicPlaylistsController.tags,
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
                  child: dynamicPlaylistsController.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : dynamicPlaylistsController.error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(t.tracksLoadError),
                                const SizedBox(height: ApplicationDimensions.spacingSmall),
                                FilledButton(
                                  onPressed: dynamicPlaylistsController.load,
                                  child: Text(t.retry),
                                ),
                              ],
                            ),
                          ),
                        )
                      : dynamicPlaylistsController.tagFilteringController == null
                      ? const SizedBox.shrink()
                      : PagedTrackListView(
                          controller: dynamicPlaylistsController.tagFilteringController!.pagedTrackListController,
                          builder: (context) {
                            return TrackListSection(
                              trackPaths: dynamicPlaylistsController.matchingPaths.toSet(),
                              tracks: dynamicPlaylistsController.tracks,
                              playingTrack: currentTrack?.path,
                              bottomOffset: playerOverlayController.isVisible ? ApplicationDimensions.miniPlayerOverlayHeight : null,
                              sorting: dynamicPlaylistsController.sorting,
                              onSortingChanged: dynamicPlaylistsController.setSorting,
                              onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
                            );
                          },
                          emptyMessage: t.tagFilterEmptyResult,
                          retryButtonText: t.retry,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  void _toggleTag(String tagName) {
    setState(() {
      if (!_selectedTags.remove(tagName)) {
        _selectedTags.add(tagName);
      }

      if (!_isEditingDynamicPlaylist) {
        _activePlaylist = null;
      }
    });

    context.read<DynamicPlaylistsController>().applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
  }

  void _clearFilters() {
    setState(() {
      _selectedTags.clear();
      _selectedMatchMode = TagMatchMode.all;
      _activePlaylist = null;
    });

    context.read<DynamicPlaylistsController>().applyFilter(TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));
  }

  Future<bool> _saveDynamicPlaylist(String name, Color color) async {
    if (!_isCreatingDynamicPlaylist && _activePlaylist == null) return false;

    final t = Translations.of(context);
    final dynamicPlaylistsController = context.read<DynamicPlaylistsController>();
    final dynamicPlaylist = DynamicPlaylist(name: name, color: ColorConverter.colorToHexadecimal(color), filter: TagFilter(tags: Set<String>.unmodifiable(_selectedTags), mode: _selectedMatchMode));

    final success = _isCreatingDynamicPlaylist ? await dynamicPlaylistsController.createDynamicPlaylist(dynamicPlaylist) : await dynamicPlaylistsController.editDynamicPlaylist(_activePlaylist!, dynamicPlaylist);
    if (!mounted) return false;

    if (!success) {
      _displaySnackBar(_getDynamicPlaylistErrorMessage(dynamicPlaylistsController.error!));
      return false;
    }

    _displaySnackBar(_isCreatingDynamicPlaylist ? t.dynamicPlaylistCreated(name: name) : t.dynamicPlaylistUpdated(name: name));

    setState(() {
      if (!_isCreatingDynamicPlaylist) {
        _activePlaylist = name;
      }
      
      _isCreatingDynamicPlaylist = false;
      _isEditingDynamicPlaylist = false;
    });

    return true;
  }

  Future<bool> _removeDynamicPlaylist() async {
    if (_activePlaylist == null) return false;

    final t = Translations.of(context);
    final dynamicPlaylistsController = context.read<DynamicPlaylistsController>();

    final success = await dynamicPlaylistsController.removeDynamicPlaylist(_activePlaylist!);
    if (!mounted) return false;

    if (!success) {
      _displaySnackBar(_getDynamicPlaylistErrorMessage(dynamicPlaylistsController.error!));
      return false;
    }

    _displaySnackBar(t.dynamicPlaylistRemoved(name: _activePlaylist!));

    setState(() {
      _activePlaylist = null;
    });
    
    return true;
  }

  void _cancelEditor() {
    setState(() {
      if (_isEditingDynamicPlaylist) {
        final dynamicPlaylist = context.read<DynamicPlaylistsController>().getDynamicPlaylistByName(_activePlaylist!);

        _selectedTags = Set.from(dynamicPlaylist.filter.tags);
        _selectedMatchMode = dynamicPlaylist.filter.mode;
      }

      _isCreatingDynamicPlaylist = false;
      _isEditingDynamicPlaylist = false;
    });
  }

  Future<void> _onTagsChanged() async {
    final dynamicPlaylistsController = context.read<DynamicPlaylistsController>();

    try {
      await dynamicPlaylistsController.reloadTags();
    } catch (error, stackTrace) {
      debugPrint('Failed to reload tags: $error');
      debugPrintStack(stackTrace: stackTrace);
      return;
    }

    if (!mounted) return;

    setState(() {
      final active = _activePlaylist;

      if (active != null && dynamicPlaylistsController.hasDynamicPlaylist(active)) {
        if (!_isCreatingDynamicPlaylist && !_isEditingDynamicPlaylist) {
          _selectedTags = {...dynamicPlaylistsController.getDynamicPlaylistByName(active).filter.tags};
        }
      } else {
        _activePlaylist = null;
        _selectedTags.retainAll(dynamicPlaylistsController.tags.map((tag) => tag.name));
      }
    });

    await dynamicPlaylistsController.applyFilter(TagFilter(tags: Set.unmodifiable(_selectedTags), mode: _selectedMatchMode));
  }

  void _displaySnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _getDynamicPlaylistErrorMessage(Object error) {
    final t = Translations.of(context);

    return switch (error) {
      DynamicPlaylistNameEmpty() => t.dynamicPlaylistNameEmptyError,
      DynamicPlaylistNameTaken() => t.dynamicPlaylistNameTakenError,
      _ => t.error,
    };
  }
}