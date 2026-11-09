import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/shared/features/track_browser/domain/track_menu_action.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_section.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_context_extension.dart';
import 'package:music_player/shared/features/track_tags/presentation/edit_track_tags_page.dart';
import 'package:provider/provider.dart';

class PlaylistPage extends StatefulWidget {
  final Playlist playlist;

  const PlaylistPage({
    super.key,
    required this.playlist,
  });

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  late Playlist _playlist;

  late final InfiniteScrollHandler _pagination;
  bool _paginationInitialized = false;

  @override
  void initState() {
    super.initState();
    _playlist = widget.playlist;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_paginationInitialized) return;
    _paginationInitialized = true;

    final loader = context.read<TrackBatchLoader>();

    _pagination = InfiniteScrollHandler(
      isLoading: () => loader.isLoading,
      hasMore: () => loader.hasMore,
      error: () => loader.error,
      loadNextBatch: loader.loadNextBatch,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _pagination.loadUntilScrollable();
      }
    });
  }

  @override
  void dispose() {
    _pagination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = context.watch<TrackBatchLoader>();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(_playlist.name),
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _pagination.scrollController,
          slivers: [
            TrackListSection(
              trackPaths: loader.tracksToLoad.toSet(),
              tracks: loader.tracks,
              onTrackTap: context.openTrackPlayer,
              menuBuilder: (track) => [
                TrackMenuAction(
                  label: 'Edit tags',
                  icon: Icons.edit,
                  onSelected: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditTrackTagsPage(track: track),
                      ),
                    );
                  },
                ),
                TrackMenuAction(
                  label: 'Remove from playlist',
                  icon: Icons.remove_circle_outline,
                  onSelected: () {
                    _removeTrackFromPlaylist(track.path);
                  },
                ),
              ],
            ),
            if (loader.error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text('Could not load tracks: ${loader.error}'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: loader.isLoading
                            ? null
                            : loader.loadNextBatch,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (loader.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              )
            else if (loader.tracks.isEmpty && !loader.hasMore)
              const SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('This playlist is empty.'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeTrackFromPlaylist(String trackPath) async {
    final playlistsRepository = context.read<PlaylistsRepository>();

    try {
      await playlistsRepository.removeTrackFromPlaylist(trackPath, _playlist.name);

      if (!mounted) return;

      final updatedPlaylists = await playlistsRepository.getPlaylists();

      if (!mounted) return;

      final updatedPlaylist = updatedPlaylists.firstWhere((playlist) => playlist.name == _playlist.name);

      final loader = context.read<TrackBatchLoader>();

      setState(() {
        _playlist = updatedPlaylist;
      });

      loader.replaceTracksToLoad(updatedPlaylist.tracks.toList()..sort());

      await loader.loadNextBatch();

      if (!mounted) return;

      await _pagination.loadUntilScrollable();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not remove track: $error'),
        ),
      );
    }
  }
}