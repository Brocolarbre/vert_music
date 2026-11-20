import 'package:flutter/material.dart';
import 'package:music_player/core/permission_service/domain/permission_service.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/core/settings/domain/collection_list_item_type.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_directory.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_sorting.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/track_menu_action.dart';
import 'package:music_player/shared/features/track_browser/domain/track_sorting.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_section.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_browser_controller.dart';
import 'package:music_player/shared/features/track_browser/presentation/item/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_section.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:music_player/shared/features/track_tags/presentation/edit_track_tags_page.dart';
import 'package:music_player/shared/widgets/permission/permission_denied_view.dart';
import 'package:music_player/theme/tokens/application_colors.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

class TrackBrowser extends StatelessWidget {
  final String path;
  final TrackBrowserMode mode;
  final CollectionListItemType collectionListItemType;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  
  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<String>? onSelectionChanged;

  const TrackBrowser({
    super.key,
    required this.path,
    required this.mode,
    this.collectionListItemType = CollectionListItemType.vertical,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onTrackTap,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TrackBrowserController(
        permissionService: context.read<PermissionService>(),
        trackRepository: context.read<TrackRepository>(),
        trackLoader: context.read<TrackLoader>(),
        settingsServiceController: context.read<SettingsServiceController>(),
        mode: mode,
      )..open(path),
      child: _TrackBrowserView(
        mode: mode,
        collectionListItemType: collectionListItemType,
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
  final CollectionListItemType collectionListItemType;

  final Function(Track track, TrackList tracks)? onTrackTap;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  final ValueChanged<String>? onSelectionChanged;

  const _TrackBrowserView({
    required this.mode,
    required this.collectionListItemType,
    required this.onTrackTap,
    required this.isSelectionEnabled,
    required this.selectedTrackPaths,
    required this.onSelectionChanged,
  });

  @override
  State<_TrackBrowserView> createState() => _TrackBrowserViewState();
}

class _TrackBrowserViewState extends State<_TrackBrowserView> {
  late final InfiniteScrollHandler _pagination;
  bool _paginationInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_paginationInitialized) return;
    _paginationInitialized = true;

    final controller = context.read<TrackBrowserController>();

    _pagination = InfiniteScrollHandler(
      isLoading: () => controller.isLoading,
      hasMore: () => controller.hasMore,
      error: () => controller.error,
      loadNextBatch: controller.loadNextBatch,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      final controller = context.read<TrackBrowserController>();
      if (controller.error != null) return;

      _pagination.loadUntilScrollable();
    });
  }

  @override
  void dispose() {
    _pagination.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TrackBrowserController>();

    if (controller.permissionError case final error?) {
      return PermissionDeniedView(
        title: 'Audio access required',
        description: 'Allow audio access in your device settings to browse your music.',
        permanentlyDeniedDescription: 'Music Player needs access to your audio files to display your music.',
        error: error,
        onRetry: () async {
          await controller.retry();

          if (controller.error == null) {
            await _pagination.loadUntilScrollable();
          }
        },
      );
    }

    if (controller.error != null) {
      return Center(
        child: Text('Something went wrong: ${controller.error}'),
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
        controller: _pagination.scrollController,
        slivers: [
          if (widget.mode == TrackBrowserMode.folders)
            _buildPath(controller),
          
          if (widget.mode == TrackBrowserMode.folders)
            _buildFolders(controller),
      
          _buildTracks(controller),
      
          if (controller.isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(ApplicationDimensions.spacingSmall),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: theme.dividerColor.withValues(alpha: ApplicationColors.opacitySubtle),
                  width: ApplicationDimensions.borderThin,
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
          PopupMenuButton<CollectionListItemType>(
            initialValue: widget.collectionListItemType,
            onSelected: (itemType) {
              context.read<SettingsServiceController>().setCollectionListItemType(itemType);
            },
            icon: Icon(
              switch (widget.collectionListItemType) {
                CollectionListItemType.horizontal => Icons.keyboard_arrow_right,
                CollectionListItemType.vertical => Icons.keyboard_arrow_down,
              },
            ),
            itemBuilder: (context) => [
              _listItemTypeItem(CollectionListItemType.horizontal, 'Horizontal'),
              _listItemTypeItem(CollectionListItemType.vertical, 'Vertical'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFolders(TrackBrowserController controller) {
    if (controller.directories.isEmpty) {
      return SliverToBoxAdapter(child: const SizedBox.shrink());
    }

    return CollectionSection<TrackDirectory>(
      collections: controller.directories,
      getName: (directory) => p.basename(directory.path),
      getElementCount: (directory) => directory.tracks.length,
      buildItem: (directory) => CollectionItemData(
        title: p.basename(directory.path),
        subtitle: '${directory.tracks.length} tracks',
        icon: Icons.folder,
        onTap: () => _openDirectory(controller, directory.path),
        onLongPress: () {},
      ),
      collectionTypeName: 'Folders',
      initialSorting: CollectionSorting.alphabeticalAscending,
      viewType: CollectionViewType.list,
      listItemType: widget.collectionListItemType,
    );
  }

  Widget _buildTracks(TrackBrowserController controller) {
    return TrackListSection(
      trackPaths: controller.trackPaths.toSet(),
      tracks: controller.tracks,
      isSelectionEnabled: widget.isSelectionEnabled,
      selectedTrackPaths: widget.selectedTrackPaths,
      onTrackTap: widget.onTrackTap,
      onSelectionChanged: widget.onSelectionChanged,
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
      ],
      initialSorting: TrackSorting.alphabeticalAscending,
    );
  }

  Future<void> _openDirectory(TrackBrowserController controller, String path) async {
    await controller.open(path);

    if (!mounted) return;

    await _pagination.loadUntilScrollable();
  }

  PopupMenuItem<CollectionListItemType> _listItemTypeItem(CollectionListItemType listItemType, String label) {
    return PopupMenuItem(
      value: listItemType,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (listItemType ==  widget.collectionListItemType)
            const Icon(Icons.check, size: ApplicationDimensions.iconSmall),
        ],
      ),
    );
  }
}