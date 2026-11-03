import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_batch_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/track_list_view.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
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
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController()..addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUntilScrollable();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = context.watch<TrackBatchLoader>();
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.playlist.name),
      ),
      body: SafeArea(
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            TrackListView(
              tracks: loader.tracks,
              onTrackTap: (track, tracks) {
                final player = context.read<TrackPlayerController>();
      
                player.setTrackList(tracks);
                player.play();
            
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => TrackPlayer(track: track),
                  ),
                );
              },
              showHeading: false,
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

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final loader = context.read<TrackBatchLoader>();

    if (loader.error != null) return;

    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      loader.loadNextBatch();
    }
  }

  Future<void> _loadUntilScrollable() async {
    final loader = context.read<TrackBatchLoader>();

    while (mounted) {
      await WidgetsBinding.instance.endOfFrame;

      if (!mounted) return;
      if (loader.error != null) return;
      if (loader.isLoading) continue;
      if (!loader.hasMore) return;
      if (!_scrollController.hasClients) return;
      if (_scrollController.position.maxScrollExtent > 0) return;

      await loader.loadNextBatch();
    }
  }
}