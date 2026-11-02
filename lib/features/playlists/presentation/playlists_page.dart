import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/features/playlists/presentation/playlist_page.dart';
import 'package:music_player/shared/features/track_browser/application/track_batch_loader.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_grid_view.dart';
import 'package:provider/provider.dart';

class PlaylistsPage extends StatefulWidget {
  const PlaylistsPage({super.key});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  List<Playlist> _playlists = [];

  bool _isLoading = true;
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
      final tagPlaylists = await playlistsRepository.getPlaylists();

      if (!mounted) return;

      setState(() {
        _playlists = tagPlaylists;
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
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
            ),
          CollectionGridView(
            collections: _playlists.map(
              (playlist) => CollectionItemData(
                title: playlist.name,
                subtitle: '${playlist.tracks.length} tracks',
                icon: Icons.format_list_bulleted,
                onTap: () {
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
              )
            ).toList(),
          ),
        ],
      ),
    );
  }
}