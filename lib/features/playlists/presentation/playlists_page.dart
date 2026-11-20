import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/features/playlists/presentation/playlist_page.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_section.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_selector.dart';
import 'package:music_player/shared/widgets/label/label_editor.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:music_player/utils/color_utils.dart';
import 'package:music_player/utils/storage/application_files.dart';
import 'package:provider/provider.dart';

class PlaylistsPage extends StatefulWidget {
  const PlaylistsPage({super.key});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  Set<Playlist> _playlists = {};

  final Set<String> _selectedPlaylists = {};
  final Set<String> _selectedTracks = {};

  bool _isCreatingPlaylist = false;
  bool _isEditingPlaylist = false;
  bool _isLoading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final itemsPerRow = context.select<SettingsServiceController, int>(
      (controller) => controller.settings.playlistsPageItemsPerRow,
    );

    return SafeArea(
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
                                _selectedTracks.addAll(_playlists.firstWhere((playlist) => playlist.name == _selectedPlaylists.first).tracks);
                              });
                            },
                            icon: const Icon(Icons.edit_note),
                          ),
                        IconButton(
                          onPressed: () async {
                            await _removePlaylists(_selectedPlaylists);
                          },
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
                if (_isLoading)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (_error != null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Could not load playlists: $_error'),
                            const SizedBox(height: ApplicationDimensions.spacingSmall),
                            FilledButton(
                              onPressed: _loadData,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else if (_playlists.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text('No playlists found.'),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(ApplicationDimensions.spacingExtraSmall),
                    sliver: CollectionSection<Playlist>(
                      collections: _playlists.toList(),
                      getName: (playlist) => playlist.name,
                      getElementCount: (playlist) => playlist.tracks.length,
                      buildItem: (playlist) => CollectionItemData(
                        title: playlist.name,
                        subtitle: '${playlist.tracks.length} tracks',
                        icon: Icons.format_list_bulleted,
                        onTap: () => _openPlaylist(playlist),
                        onLongPress: () => _togglePlaylistSelection(playlist.name),
                        selected: _selectedPlaylists.contains(playlist.name),
                      ),
                      collectionTypeName: 'Playlists',
                      initialItemsPerRow: itemsPerRow,
                      viewType: CollectionViewType.grid,
                    ),
                  ),
              ],
            )
          : Column(
              children: [
                LabelEditor(
                  onConfirm: (name, color) async {
                    if (_isCreatingPlaylist) {
                      final success = await _createPlaylist(name, color, Set<String>.unmodifiable(_selectedTracks));
                      if (!success) return false;
                    } else if (_isEditingPlaylist) {
                      final success = await _editPlaylist(_selectedPlaylists.first, name, color, Set<String>.unmodifiable(_selectedTracks));
                      if (!success) return false;
                    }
                    
                    if (!mounted) return false;

                    setState(() {
                      _isCreatingPlaylist = false;
                      _isEditingPlaylist = false;
                      _selectedTracks.clear();
                    });

                    return true;
                  },
                  onCancel: () {
                    setState(() {
                      _isCreatingPlaylist = false;
                      _isEditingPlaylist = false;
                      _selectedTracks.clear();
                    });
                  },
                  name: _isEditingPlaylist ? _selectedPlaylists.first : null,
                  color: _isEditingPlaylist ? ColorUtils.hexadecimalToColor(_playlists.firstWhere((playlist) => playlist.name == _selectedPlaylists.first).color) : null,
                  hint: 'Playlist name',
                ),
                Expanded(
                  child: TrackSelector(
                    path: ApplicationFiles.musicDirectory,
                    initiallySelectedTracks: _selectedTracks,
                    onToggle: (track) {
                      if (!_selectedTracks.remove(track)) {
                        _selectedTracks.add(track);
                      }
                    },
                    trackBrowserMode: TrackBrowserMode.tracks,
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _openPlaylist(Playlist playlist) async {
    if (_selectedPlaylists.isNotEmpty) {
      _togglePlaylistSelection(playlist.name);
      return;
    }

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => TrackBatchLoader(
            tracksToLoad: playlist.tracks.toList(),
            batchSize: context.read<SettingsServiceController>().settings.loadBatchSize,
            trackLoader: context.read<TrackLoader>(),
          )..loadNextBatch(),
          child: PlaylistPage(playlist: playlist),
        ),
      ),
    );

    if (mounted) {
      await _loadData();
    }
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final playlistsRepository = context.read<PlaylistsRepository>();
      final playlists = await playlistsRepository.getPlaylists();

      if (!mounted) return;

      setState(() {
        _playlists = playlists;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _displaySnackBar(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  void _togglePlaylistSelection(String playlist) {
    setState(() {
      if (!_selectedPlaylists.remove(playlist)) {
        _selectedPlaylists.add(playlist);
      }
    });
  }

  Future<bool> _editPlaylist(String name, String newName, Color color, Set<String> tracks) async {
    final normalizedName = newName.trim();

    if (normalizedName.isEmpty) {
      _displaySnackBar('Playlist name cannot be empty.');
      return false;
    }

    if (newName != name && _playlists.any((playlist) => playlist.name == normalizedName)) {
      _displaySnackBar('A playlist with this name already exists.');
      return false;
    }

    if (tracks.isEmpty) {
      _displaySnackBar('Select at least one track to create a playlist.');
      return false;
    }

    final newPlaylist = Playlist(
      name: normalizedName,
      color: ColorUtils.colorToHexadecimal(color),
      tracks: tracks,
    );

    final playlistsRepository = context.read<PlaylistsRepository>();

    await playlistsRepository.editPlaylist(name, newPlaylist);
    if (!mounted) return false;

    final updatedPlaylists = await playlistsRepository.getPlaylists();

    if (!mounted) return false;

    setState(() {
      _playlists = updatedPlaylists;
      _selectedPlaylists.clear();
    });

    _displaySnackBar('Playlist "$name" edited.');
    return true;
  }

  Future<bool> _createPlaylist(String name, Color color, Set<String> tracks) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      _displaySnackBar('Playlist name cannot be empty.');
      return false;
    }

    if (_playlists.any((playlist) => playlist.name == normalizedName)) {
      _displaySnackBar('A playlist with this name already exists.');
      return false;
    }

    if (tracks.isEmpty) {
      _displaySnackBar('Select at least one track to create a playlist.');
      return false;
    }

    final playlist = Playlist(
      name: normalizedName,
      color: ColorUtils.colorToHexadecimal(color),
      tracks: tracks,
    );

    final playlistsRepository = context.read<PlaylistsRepository>();
    await playlistsRepository.createPlaylist(playlist);

    if (!mounted) return false;

    final updatedPlaylists = await playlistsRepository.getPlaylists();

    if (!mounted) return false;

    setState(() {
      _playlists = updatedPlaylists;
    });

    _displaySnackBar('Playlist "${playlist.name}" created.');
    return true;
  }

  Future<void> _removePlaylists(Set<String> playlists) async {
    if (playlists.isEmpty) return;

    final playlistsToRemove = Set.of(playlists);

    final playlistsRepository = context.read<PlaylistsRepository>();
    await playlistsRepository.removePlaylists(playlistsToRemove);

    if (!mounted) return;

    final updatedPlaylists = await playlistsRepository.getPlaylists();

    if (!mounted) return;
    
    setState(() {
      _selectedPlaylists.clear();
      _playlists = updatedPlaylists;
    });

    if (playlistsToRemove.length == 1) {
      _displaySnackBar('Playlist "${playlistsToRemove.first}" removed.');
    } else {
      _displaySnackBar('Removed ${playlistsToRemove.length} playlists.');
    }
  }
}