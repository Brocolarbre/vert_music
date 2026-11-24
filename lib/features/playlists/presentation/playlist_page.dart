import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/item/edit_track_tags_menu_action.dart';
import 'package:music_player/features/playlists/domain/playlist.dart';
import 'package:music_player/features/playlists/domain/playlist_repository.dart';
import 'package:music_player/features/browser/presentation/item/track_menu_action.dart';
import 'package:music_player/features/browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/features/browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/features/browser/presentation/collection/track_list_section.dart';
import 'package:music_player/features/player/presentation/overlay/player_context_extension.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';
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
    final t = Translations.of(context);
    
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
              onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
              menuBuilder: (track) => [
                EditTrackTagsMenuAction.build(context: context, track: track),
                TrackMenuAction(
                  label: t.removeFromPlaylist,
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
                  padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                  child: Column(
                    children: [
                      Text(t.tracksLoadError(error: loader.error.toString())),
                      const SizedBox(height: ApplicationDimensions.spacingSmall),
                      FilledButton(
                        onPressed: loader.isLoading
                          ? null
                          : loader.loadNextBatch,
                        child: Text(t.retry),
                      ),
                    ],
                  ),
                ),
              )
            else if (loader.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
              )
            else if (loader.tracks.isEmpty && !loader.hasMore)
              SliverToBoxAdapter(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(ApplicationDimensions.spacingLarge),
                    child: Text(t.playlistEmpty),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _removeTrackFromPlaylist(String trackPath) async {
    final playlistsRepository = context.read<PlaylistRepository>();

    try {
      await playlistsRepository.removeTrackFromPlaylist(trackPath, _playlist.name);
      if (!mounted) return;

      final updatedPlaylists = await playlistsRepository.getPlaylists();
      if (!mounted) return;

      final updatedPlaylist = updatedPlaylists.firstWhere((playlist) => playlist.name == _playlist.name);

      setState(() {
        _playlist = updatedPlaylist;
      });

      final loader = context.read<TrackBatchLoader>();
      loader.replaceTracksToLoad(updatedPlaylist.tracks.toList()..sort());

      await loader.loadNextBatch();
      if (!mounted) return;

      await _pagination.loadUntilScrollable();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.removeTrackError(error: error.toString()))));
    }
  }
}