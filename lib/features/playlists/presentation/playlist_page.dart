import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/presentation/item/edit_track_tags_menu_action.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';
import 'package:vert_music/features/browser/presentation/item/track_menu_action.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_section.dart';
import 'package:vert_music/features/player/presentation/overlay/player_context_extension.dart';
import 'package:vert_music/localization/localization.g.dart';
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

  StreamSubscription<LibraryChanges>? _librarySubscription;
  bool _isReordering = false;

  @override
  void initState() {
    super.initState();
    _playlist = widget.playlist;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<PagedTrackListController>().pagination.loadUntilScrollable();
    });

    _librarySubscription = context.read<LibraryRepository>().changes.listen(_onLibraryChanged);
  }

  @override
  void dispose() {
    _librarySubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pagedTrackListController = context.read<PagedTrackListController>();
    final playerOverlayController = context.watch<PlayerOverlayController>();
    final t = Translations.of(context);
    
    return PopScope(
      canPop: !_isReordering,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _isReordering = false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_playlist.name),
          actions: [
            if (_isReordering)
              IconButton(
                icon: const Icon(Icons.check),
                onPressed: () => setState(() => _isReordering = false),
              ),
          ],
        ),
        body: SafeArea(
          child: PagedTrackListView(
            controller: pagedTrackListController,
            emptyMessage: t.playlistEmpty,
            retryButtonText: t.retry,
            builder: (context) {
              final isCustom = pagedTrackListController.sorting == TrackSorting.custom;

              final currentTrack = context.select<PlayerController, Track?>(
                (player) => player.currentTrack,
              );

              return TrackListSection(
                trackPaths: pagedTrackListController.trackPaths.toSet(),
                tracks: pagedTrackListController.tracks,
                playingTrack: currentTrack?.path,
                bottomOffset: playerOverlayController.isVisible ? ApplicationDimensions.miniPlayerOverlayHeight : null,
                sorting: pagedTrackListController.sorting,
                isReorderEnabled: _isReordering,
                onSortingChanged: (sorting) {
                  setState(() => _isReordering = false);
                  pagedTrackListController.setSorting(sorting);
                },
                availableSortings: TrackSorting.values,
                onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
                onTrackLongPress: isCustom && !_isReordering
                  ? (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _isReordering = true);
                    }
                  : null,
                onReorder: isCustom && _isReordering ? _onReorder : null,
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
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    final pagedTrackListController = context.read<PagedTrackListController>();

    pagedTrackListController.moveTrack(oldIndex, newIndex);

    try {
      await context.read<PlaylistRepository>().reorderPlaylist(_playlist.name, pagedTrackListController.trackPaths);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.playlistReorderError)));

      await _reloadPlaylist();
    }
  }

  Future<void> _removeTrackFromPlaylist(String trackPath) async {
    final pagedTrackListController = context.read<PagedTrackListController>();

    try {
      await context.read<PlaylistRepository>().removeTrackFromPlaylist(trackPath, _playlist.name);
      if (!mounted) return;

      pagedTrackListController.removeTrack(trackPath);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.removeTrackError)));
    }
  }

  Future<void> _reloadPlaylist() async {
    final playlists = await context.read<PlaylistRepository>().getPlaylists();
    if (!mounted) return;

    final updatedPlaylist = playlists.firstWhere((playlist) => playlist.name == _playlist.name);

    setState(() {
      _playlist = updatedPlaylist;
    });

    await context.read<PagedTrackListController>().load(updatedPlaylist.tracks);
  }

  Future<void> _onLibraryChanged(LibraryChanges changes) async {
    try {
      await _reloadPlaylist();
    } catch (error, stackTrace) {
      debugPrint('Failed to refresh the playlist after a library change: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}