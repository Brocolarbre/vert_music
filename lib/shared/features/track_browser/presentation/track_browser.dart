import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/shared/features/track_browser/application/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/folder_grid_item.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:provider/provider.dart';
import 'track_item.dart';

class TrackBrowser extends StatelessWidget {
  final String path;
  final TrackBrowserMode mode;
  final Function(Track track, TrackList tracks) onTrackTap;

  const TrackBrowser({
    super.key,
    required this.path,
    required this.mode,
    required this.onTrackTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TrackBrowserController(
        trackRepository: context.read<TrackRepository>(),
        trackLoader: context.read<TrackLoader>(),
        mode: mode,
      )..open(path),
      child: _TrackBrowserView(
        mode: mode,
        onTrackTap: onTrackTap,
      ),
    );
  }
}

class _TrackBrowserView extends StatefulWidget {
  final TrackBrowserMode mode;
  final Function(Track track, TrackList tracks) onTrackTap;

  const _TrackBrowserView({
    required this.mode,
    required this.onTrackTap,
  });

  @override
  State<StatefulWidget> createState() => _TrackBrowserViewState();
}

class _TrackBrowserViewState extends State<_TrackBrowserView> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController()..addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadUntilScrollable();
    });
  }

  Future<void> _loadUntilScrollable() async {
    final controller = context.read<TrackBrowserController>();

    while (mounted) {
      await WidgetsBinding.instance.endOfFrame;

      if (!mounted) {
        return;
      }

      if (controller.isLoading) {
        continue;
      }

      if (!controller.hasMore) {
        return;
      }

      final isViewportFilled = _scrollController.position.maxScrollExtent > 0;

      if (isViewportFilled) {
        return;
      }

      await controller.loadNextBatch();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }

    final controller = context.read<TrackBrowserController>();

    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      controller.loadNextBatch();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TrackBrowserController>();

    if (controller.error != null) {
      return Center(
        child: Text('Error: ${controller.error}'),
      );
    }

    return PopScope(
      canPop: !controller.canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          return;
        }

        controller.goBack();
      },
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          if (widget.mode == TrackBrowserMode.folders)
            _buildPath(controller),
          
          if (widget.mode == TrackBrowserMode.folders)
            _buildFolders(controller),
      
          _buildTracks(controller),
      
          if (controller.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPath(TrackBrowserController controller) {
    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(12.0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: theme.dividerColor.withValues(alpha: 0.2),
              width: 1.0,
            ),
          ),
        ),
        child: Text(
          controller.path ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildFolders(TrackBrowserController controller) {
    if (controller.directories.isEmpty) {
      return SliverToBoxAdapter(child: const SizedBox.shrink());
    }

    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                child: Text(
                'Folders',
                style: theme.textTheme.headlineMedium,
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: controller.directories.map((directory) {
                  return FolderGridItem(
                    trackDirectory: directory,
                    onTap: () => controller.open(directory.path),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTracks(TrackBrowserController controller) {
    final theme = Theme.of(context);

    return SliverMainAxisGroup(
    slivers: [
      if (controller.tracks.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              top: 16.0,
              bottom: 8.0,
            ),
            child: Text(
              'Tracks',
              style: theme.textTheme.headlineMedium,
            ),
          ),
        ),

      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final track = controller.tracks[index];

            return TrackItem(
              track: track,
              onTap: () {
                widget.onTrackTap(
                  track,
                  TrackList(controller.tracks, index),
                );
              },
            );
          },
          childCount: controller.tracks.length,
        ),
      ),
    ],
  );

    /*return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final track = controller.tracks[index];

          return TrackItem(
            track: track,
            onTap: () {
              widget.onTrackTap(track, TrackList(controller.tracks, index));
            },
          );
        },
        childCount: controller.tracks.length,
      ),
    );*/
  }
}