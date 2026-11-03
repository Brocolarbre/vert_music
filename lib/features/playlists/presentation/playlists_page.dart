import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/features/playlists/presentation/playlist_page.dart';
import 'package:music_player/shared/features/track_browser/application/track_batch_loader.dart';
import 'package:music_player/shared/features/track_browser/application/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_grid_view.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_selector.dart';
import 'package:music_player/shared/widgets/label/label_editor.dart';
import 'package:music_player/utils/color_utils.dart';
import 'package:music_player/utils/constants/application_paths.dart';
import 'package:provider/provider.dart';

class PlaylistsPage extends StatefulWidget {
  const PlaylistsPage({super.key});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  List<Playlist> _playlists = [];

  Set<String> _selectedPlaylists = {};
  Set<String> _selectedTracks = {};

  bool _isCreatingPlaylist = false;
  bool _isLoading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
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

  Future<bool> _createPlaylist(String name, Color color, Set<String> tracks) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      _displaySnackBar('Playlist name cannot be empty.');
      return false;
    }

    if (_playlists.any((tagPlaylist) => tagPlaylist.name == normalizedName)) {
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

    final tagPlaylistsService = context.read<PlaylistsRepository>();
    await tagPlaylistsService.createPlaylist(playlist);

    if (!mounted) return false;

    final updatedTagPlaylists = await tagPlaylistsService.getPlaylists();
    setState(() {
      _playlists = updatedTagPlaylists;
    });

    if (!mounted) return false;

    _displaySnackBar('Playlist "${playlist.name}" created.');
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          if (!_isCreatingPlaylist) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isCreatingPlaylist = true;
                    });
                  },
                  icon: Icon(Icons.add),
                ),
              ],
            ),
            if (_isLoading)
              Center(
                child: CircularProgressIndicator(),
              )
            else if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load playlists: $_error'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: _isLoading ? null : _loadData,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_playlists.isEmpty)
              Center(
                child: Text('No playlists found.'),
              )
            else
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: CollectionGridView(
                    collections: _playlists.map(
                      (playlist) {
                        final selected = _selectedPlaylists.contains(playlist.name);
                  
                        return CollectionItemData(
                          title: playlist.name,
                          subtitle: '${playlist.tracks.length} tracks',
                          icon: Icons.format_list_bulleted,
                          onTap: () {
                            if (_selectedPlaylists.isNotEmpty) {
                              _togglePlaylistSelection(playlist.name);
                              return;
                            }
                  
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ChangeNotifierProvider(
                                  create: (_) => TrackBatchLoader(
                                    tracksToLoad: playlist.tracks.toList(),
                                    batchSize: 10,
                                    trackLoader: context.read<TrackLoader>(),
                                  )..loadNextBatch(),
                                  child: PlaylistPage(playlist: playlist),
                                ),
                              ),
                            );
                          },
                          onLongPress: () {
                            _togglePlaylistSelection(playlist.name);
                          },
                          selected: selected,
                        );
                      }
                    ).toList(),
                    itemsPerRow: 2,
                    spacing: 0.0,
                  ),
                ),
              ),
          ] else ...[
            LabelEditor(
              onConfirm: (name, color) async {
                if (!await _createPlaylist(name, color, Set<String>.unmodifiable(_selectedTracks))) return;

                if (!mounted) return;

                setState(() {
                  _isCreatingPlaylist = false;
                  _selectedTracks.clear();
                });
              },
              onCancel: () {
                setState(() {
                  _isCreatingPlaylist = false;
                  _selectedTracks.clear();
                });
              },
              hint: 'Playlist name',
            ),
            Expanded(
              child: TrackSelector(
                path: ApplicationPaths.musicDirectory,
                initiallySelectedTracks: {},
                onToggle: (track) {
                  if (!_selectedTracks.remove(track)) {
                    _selectedTracks.add(track);
                  }
                },
                trackBrowserMode: TrackBrowserMode.tracks,
              ),
            ),
          ],
        ],
      ),
    );
  }
}