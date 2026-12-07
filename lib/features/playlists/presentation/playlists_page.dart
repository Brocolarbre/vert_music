import 'package:flutter/material.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/features/browser/domain/collection_view_type.dart';
import 'package:vert_music/features/browser/domain/track_browser_mode.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/browser/domain/track_sorting_storage.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/playlists/domain/exceptions/playlist_exceptions.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';
import 'package:vert_music/features/playlists/domain/use_cases/create_playlist_use_case.dart';
import 'package:vert_music/features/playlists/domain/use_cases/edit_playlist_use_case.dart';
import 'package:vert_music/features/playlists/presentation/playlists_controller.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/playlists/presentation/playlist_page.dart';
import 'package:vert_music/features/browser/presentation/collection/collection_section.dart';
import 'package:vert_music/features/browser/presentation/item/collection_item_data.dart';
import 'package:vert_music/features/browser/presentation/track_selector.dart';
import 'package:vert_music/shared/widgets/label_editor.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/core/utils/color_converter.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';
import 'package:vert_music/shared/widgets/tab_pop_scope.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final playlistRepository = context.read<PlaylistRepository>();
    return ChangeNotifierProvider(
      create: (context) => PlaylistsController(
        playlistRepository: playlistRepository,
        createPlaylistUseCase: CreatePlaylistUseCase(playlistRepository),
        editPlaylistUseCase: EditPlaylistUseCase(playlistRepository),
      ),
      child: const _PlaylistsPageView(),
    );
  }
}

class _PlaylistsPageView extends StatefulWidget {
  const _PlaylistsPageView();

  @override
  State<_PlaylistsPageView> createState() => _PlaylistsPageViewState();
}

class _PlaylistsPageViewState extends State<_PlaylistsPageView> with AutomaticKeepAliveClientMixin {
  final Set<String> _selectedPlaylists = {};
  final Set<String> _selectedTracks = {};

  bool _isCreatingPlaylist = false;
  bool _isEditingPlaylist = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PlaylistsController>().loadPlaylists();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    final itemsPerRow = context.select<SettingsController, int>(
      (controller) => controller.settings.playlistsPageItemsPerRow,
    );

    final t = Translations.of(context);
    final playlistsController = context.watch<PlaylistsController>();

    final hasModeToCancel = _selectedPlaylists.isNotEmpty || _isCreatingPlaylist | _isEditingPlaylist;

    return TabPopScope(
      tabIndex: 2,
      canPop: !hasModeToCancel,
      onBack: _cancelMode,
      child: SafeArea(
        child: !_isCreatingPlaylist && !_isEditingPlaylist
          ? CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (_selectedPlaylists.isNotEmpty) ...[
                      if (_selectedPlaylists.length == 1)
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _isEditingPlaylist = true;
                              _selectedTracks.clear();
                              _selectedTracks.addAll(playlistsController.getPlaylistByName(_selectedPlaylists.first).tracks);
                            });
                          },
                          icon: const Icon(Icons.edit_note),
                        ),
                      IconButton(
                        onPressed: _removePlaylists,
                        icon: const Icon(Icons.delete),
                      ),
                    ],
                    IconButton(
                      onPressed: () {
                        setState(() => _isCreatingPlaylist = true);
                      },
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              if (playlistsController.isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (playlistsController.error != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(t.playlistsLoadError),
                          const SizedBox(height: ApplicationDimensions.spacingSmall),
                          FilledButton(
                            onPressed: playlistsController.loadPlaylists,
                            child: Text(t.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (playlistsController.playlists.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(t.playlistsEmpty),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.all(ApplicationDimensions.spacingExtraSmall),
                  sliver: CollectionSection<Playlist>(
                    collections: playlistsController.playlists.toList(),
                    getName: (playlist) => playlist.name,
                    getElementCount: (playlist) => playlist.tracks.length,
                    buildItem: (playlist) => CollectionItemData(
                      title: playlist.name,
                      subtitle: t.trackCount(n: playlist.tracks.length),
                      icon: Icons.format_list_bulleted,
                      onTap: () => _openPlaylist(playlist),
                      onLongPress: () => _togglePlaylistSelection(playlist.name),
                      selected: _selectedPlaylists.contains(playlist.name),
                    ),
                    collectionTypeName: t.playlists,
                    initialItemsPerRow: itemsPerRow,
                    viewType: CollectionViewType.grid,
                  ),
                ),
            ],
          )
          : Column(
              children: [
                LabelEditor(
                  onConfirm: _savePlaylist,
                  onCancel: () {
                    setState(() {
                      _isCreatingPlaylist = false;
                      _isEditingPlaylist = false;
                      _selectedTracks.clear();
                    });
                  },
                  name: _isEditingPlaylist ? _selectedPlaylists.first : null,
                  color: _isEditingPlaylist ? ColorConverter.hexadecimalToColor(playlistsController.getPlaylistByName(_selectedPlaylists.first).color) : null,
                  hint: t.playlistNameHint,
                ),
                Expanded(
                  child: TrackSelector(
                    path: context.read<MusicDirectoryProvider>().getMusicDirectory(),
                    initiallySelectedTracks: _selectedTracks,
                    onToggle: (track) {
                      if (!_selectedTracks.remove(track)) {
                        _selectedTracks.add(track);
                      }
                    },
                    browserMode: BrowserMode.tracks,
                  ),
                ),
              ],
            ),
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;

  Future<void> _openPlaylist(Playlist playlist) async {
    if (_selectedPlaylists.isNotEmpty) {
      _togglePlaylistSelection(playlist.name);
      return;
    }

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => PagedTrackListController(
            loaderService: context.read<LoaderService>(),
            metadataRepository: context.read<MetadataRepository>(),
            batchSize: context.read<SettingsController>().settings.loadBatchSize,
            sorting: TrackSorting.custom,
            sortingStorage: TrackSortingStorage.playlist(context.read<TrackSortingRepository>(), playlist.name),
          )..load(playlist.tracks),
          child: PlaylistPage(playlist: playlist),
        ),
      ),
    );

    if (!mounted) return;
    await context.read<PlaylistsController>().loadPlaylists();
  }  

  Future<bool> _savePlaylist(String name, Color color) async {
    final playlistsController = context.read<PlaylistsController>();
    final playlist = Playlist(name: name, color: ColorConverter.colorToHexadecimal(color), tracks: Set<String>.unmodifiable(_selectedTracks));

    final success = _isCreatingPlaylist ? await playlistsController.createPlaylist(playlist) : await playlistsController.editPlaylist(_selectedPlaylists.first, playlist);
    if (!mounted) return false;

    if (!success) {
      _displaySnackBar(_getPlaylistErrorMessage(playlistsController.error!));
      return false;
    }

    _displaySnackBar(_isCreatingPlaylist ? t.playlistCreated(name: name) : t.playlistUpdated(name: name));

    setState(() {
      _isCreatingPlaylist = false;
      _isEditingPlaylist = false;
      _selectedPlaylists.clear();
      _selectedTracks.clear();
    });

    return true;
  }

  Future<bool> _removePlaylists() async {
    final playlistsController = context.read<PlaylistsController>();
    final selected = Set<String>.from(_selectedPlaylists);

    final success = await playlistsController.removePlaylists(selected);
    if (!mounted) return false;

    if (!success) {
      _displaySnackBar(_getPlaylistErrorMessage(playlistsController.error!));
      return false;
    }

    if (selected.length == 1) {
      _displaySnackBar(t.playlistRemoved(name: selected.first));
    } else {
      _displaySnackBar(t.playlistsRemoved(playlistCount: selected.length));
    }

    setState(() {
      _selectedPlaylists.clear();
    });

    return true;
  }

  void _togglePlaylistSelection(String playlist) {
    setState(() {
      if (!_selectedPlaylists.remove(playlist)) {
        _selectedPlaylists.add(playlist);
      }
    });
  }

  void _cancelMode() {
    setState(() {
      if (_isCreatingPlaylist || _isEditingPlaylist) {
        _isCreatingPlaylist = false;
        _isEditingPlaylist = false;
        _selectedTracks.clear();
      } else {
        _selectedPlaylists.clear();
      }
    });
  }

  void _displaySnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  String _getPlaylistErrorMessage(Object error) {
    final t = Translations.of(context);

    return switch (error) {
      PlaylistNameEmpty() => t.playlistNameEmptyError,
      PlaylistNameTaken() => t.playlistNameTakenError,
      PlaylistEmpty() => t.playlistEmptyError,
      _ => t.error,
    };
  }
}