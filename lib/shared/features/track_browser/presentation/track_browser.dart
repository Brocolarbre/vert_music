import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/shared/features/track_browser/domain/track_sorting.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/collection_list_view.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_section.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

class TrackBrowser extends StatelessWidget {
  final String path;
  final TrackBrowserMode mode;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  
  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<String>? onSelectionChanged;

  const TrackBrowser({
    super.key,
    required this.path,
    required this.mode,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onTrackTap,
    this.onSelectionChanged,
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
        isSelectionEnabled: isSelectionEnabled,
        selectedTrackPaths: selectedTrackPaths,
        onTrackTap: onTrackTap,
        onSelectionChanged: onSelectionChanged,
      ),
    );
  }
}

class _TrackBrowserView extends StatefulWidget {
  final TrackBrowserMode mode;
  final Function(Track track, TrackList tracks)? onTrackTap;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  final ValueChanged<String>? onSelectionChanged;

  const _TrackBrowserView({
    required this.mode,
    required this.onTrackTap,
    required this.isSelectionEnabled,
    required this.selectedTrackPaths,
    required this.onSelectionChanged,
  });

  @override
  State<_TrackBrowserView> createState() => _TrackBrowserViewState();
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

  Future<void> _loadUntilScrollable() async {
    final controller = context.read<TrackBrowserController>();

    while (mounted) {
      await WidgetsBinding.instance.endOfFrame;

      if (!mounted) return;
      if (controller.isLoading) continue;
      if (!controller.hasMore) return;
      if (controller.error != null || !controller.hasMore) return;
      if (!_scrollController.hasClients) return;

      final isViewportFilled = _scrollController.position.maxScrollExtent >= 200;

      if (isViewportFilled) return;

      await controller.loadNextBatch();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final controller = context.read<TrackBrowserController>();

    if (controller.isLoading || !controller.hasMore) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 200) {
      controller.loadNextBatch();
    }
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
              padding: const EdgeInsets.only(
                bottom: 8.0
              ),
              child: Text(
                'Folders',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            CollectionListView(
              collections: controller.directories.map(
                (directory) => CollectionItemData(
                  title: p.basename(directory.path),
                  subtitle: '${directory.tracks.length} tracks',
                  icon: Icons.folder,
                  onTap: () => _openDirectory(controller, directory.path),
                  onLongPress: () {},
                )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDirectory(TrackBrowserController controller, String path) async {
  await controller.open(path);

  if (!mounted) return;

  await _loadUntilScrollable();
}

  Widget _buildTracks(TrackBrowserController controller) {
    return TrackListSection(
      tracks: controller.tracks,
      initialSorting: TrackSorting.alphabeticalAscending,
      isSelectionEnabled: widget.isSelectionEnabled,
      selectedTrackPaths: widget.selectedTrackPaths,
      onTrackTap: widget.onTrackTap,
      onSelectionChanged: widget.onSelectionChanged,
    );
  }
}