import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_section.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:vert_music/features/browser/presentation/search/search_page_controller.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/player/presentation/overlay/player_context_extension.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:provider/provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final searchPageController = context.watch<SearchPageController>();
    final playerOverlayController = context.watch<PlayerOverlayController>();
    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );
    final t = Translations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.search),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
              child: TextField(
                controller: _textController,
                decoration: InputDecoration(
                  hintText: t.search,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _textController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _textController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                  border: const OutlineInputBorder(),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
            Expanded(
              child: _textController.text.trim().isEmpty
                ? Center(
                    child: Text(t.searchHint),
                  )
                : PagedTrackListView(
                    controller: searchPageController.pagedTrackListController,
                    builder: (context) {
                      final pagedController = searchPageController.pagedTrackListController;

                      return TrackListSection(
                        trackPaths: pagedController.trackPaths.toSet(),
                        tracks: pagedController.tracks,
                        playingTrack: currentTrack?.path,
                        bottomOffset: playerOverlayController.isVisible ? ApplicationDimensions.miniPlayerOverlayHeight : null,
                        sorting: searchPageController.sorting,
                        onSortingChanged: searchPageController.setSorting,
                        showSearchButton: false,
                        onTrackTap: (track, tracks) async => await context.openTrackPlayer(tracks, initialTrackPath: track.path),
                      );
                    },
                    emptyMessage: t.searchEmptyResult,
                    retryButtonText: t.retry,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSearchChanged(String query) async {
    final searchPageController = context.read<SearchPageController>();
    await searchPageController.search(query);
  }
}