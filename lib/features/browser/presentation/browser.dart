import 'package:flutter/material.dart';
import 'package:vert_music/features/browser/domain/collection_view_type.dart';
import 'package:vert_music/features/browser/domain/track_browser_mode.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/browser/presentation/item/edit_track_tags_menu_action.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/settings/domain/settings_repository.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/settings/domain/collection_list_item_type.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/library/domain/library_directory.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/browser/domain/collection_sorting.dart';
import 'package:vert_music/features/browser/presentation/collection/collection_section.dart';
import 'package:vert_music/features/browser/presentation/browser_controller.dart';
import 'package:vert_music/features/browser/presentation/item/collection_item_data.dart';
import 'package:vert_music/features/browser/presentation/collection/track_list_section.dart';
import 'package:vert_music/features/player/domain/track_list.dart';
import 'package:vert_music/features/browser/presentation/permission_denied_view.dart';
import 'package:vert_music/core/theme/colors.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/localization/localization.g.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:vert_music/shared/widgets/tab_pop_scope.dart';

class Browser extends StatelessWidget {
  final String path;
  final BrowserMode mode;
  final CollectionListItemType collectionListItemType;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  
  final Function(Track track, TrackList tracks)? onTrackTap;
  final ValueChanged<String>? onSelectionChanged;

  final int? tabIndex;

  const Browser({
    super.key,
    required this.path,
    required this.mode,
    this.collectionListItemType = CollectionListItemType.vertical,
    this.isSelectionEnabled = false,
    this.selectedTrackPaths = const {},
    this.onTrackTap,
    this.onSelectionChanged,
    this.tabIndex,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BrowserController(
        permissionService: context.read<PermissionService>(),
        settingsRepository: context.read<SettingsRepository>(),
        loaderService: context.read<LoaderService>(),
        metadataRepository: context.read<MetadataRepository>(),
        trackSortingRepository: context.read<TrackSortingRepository>(),
        libraryRepository: context.read<LibraryRepository>(),
        loadBatchSize: context.read<SettingsController>().settings.loadBatchSize,
        mode: mode,
      )..open(path),
      child: _BrowserView(
        mode: mode,
        collectionListItemType: collectionListItemType,
        isSelectionEnabled: isSelectionEnabled,
        selectedTrackPaths: selectedTrackPaths,
        onTrackTap: onTrackTap,
        onSelectionChanged: onSelectionChanged,
        tabIndex: tabIndex,
      ),
    );
  }
}

class _BrowserView extends StatefulWidget {
  final BrowserMode mode;
  final CollectionListItemType collectionListItemType;

  final Function(Track track, TrackList tracks)? onTrackTap;

  final bool isSelectionEnabled;
  final Set<String> selectedTrackPaths;
  final ValueChanged<String>? onSelectionChanged;

  final int? tabIndex;

  const _BrowserView({
    required this.mode,
    required this.collectionListItemType,
    required this.onTrackTap,
    required this.isSelectionEnabled,
    required this.selectedTrackPaths,
    required this.onSelectionChanged,
    required this.tabIndex,
  });

  @override
  State<_BrowserView> createState() => _BrowserViewState();
}

class _BrowserViewState extends State<_BrowserView> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      
      final browserController = context.read<BrowserController>();
      if (browserController.error != null) return;

      browserController.pagedTrackListController.pagination.loadUntilScrollable();
    });
  }

  @override
  Widget build(BuildContext context) {
    final browserController = context.watch<BrowserController>();

    if (browserController.permissionError case final error?) {
      return PermissionDeniedView(
        title: t.audioAccessRequired,
        description: t.audioAccessDeniedDescription,
        permanentlyDeniedDescription: t.audioAccessPermanentlyDeniedDescription,
        error: error,
        onRetry: () async {
          await browserController.retry();
          if (!mounted || browserController.error != null) return;

          await browserController.pagedTrackListController.pagination.loadUntilScrollable();
        },
        onOpenApplicationSettings: browserController.openApplicationSettings,
      );
    }

    if (browserController.error != null) {
      return Center(
        child: Text(t.tracksLoadError),
      );
    }

    return TabPopScope(
      tabIndex: widget.tabIndex,
      canPop: !browserController.canGoBack,
      onBack: browserController.goBack,
      child: RefreshIndicator(
        onRefresh: browserController.synchronizeLibrary,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: browserController.pagedTrackListController.pagination.scrollController,
          slivers: [
            if (widget.mode == BrowserMode.folders)
              _buildPath(browserController),
            
            if (widget.mode == BrowserMode.folders)
              _buildFolders(browserController),
        
            _buildTracks(browserController),
        
            if (browserController.isLoading)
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
      ),
    );
  }

  Widget _buildPath(BrowserController controller) {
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
              context.read<SettingsController>().setCollectionListItemType(itemType);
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

  Widget _buildFolders(BrowserController controller) {
    if (controller.directories.isEmpty) {
      return SliverToBoxAdapter(child: const SizedBox.shrink());
    }

    return CollectionSection<LibraryDirectory>(
      collections: controller.directories,
      getName: (directory) => p.basename(directory.path),
      getElementCount: (directory) => directory.tracks.length,
      buildItem: (directory) => CollectionItemData(
        title: p.basename(directory.path),
        subtitle: t.trackCount(n: directory.tracks.length),
        icon: Icons.folder,
        onTap: () => _openDirectory(controller, directory.path),
        onLongPress: () {},
      ),
      collectionTypeName: t.folders,
      initialSorting: CollectionSorting.alphabeticalAscending,
      viewType: CollectionViewType.list,
      listItemType: widget.collectionListItemType,
    );
  }

  Widget _buildTracks(BrowserController controller) {
    final playerOverlayController = context.watch<PlayerOverlayController>();
    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );
    
    return TrackListSection(
      trackPaths: controller.trackPaths.toSet(),
      tracks: controller.tracks,
      isSelectionEnabled: widget.isSelectionEnabled,
      isReorderEnabled: false,
      selectedTrackPaths: widget.selectedTrackPaths,
      playingTrack: currentTrack?.path,
      bottomOffset: playerOverlayController.isVisible ? ApplicationDimensions.miniPlayerOverlayHeight : null,
      onTrackTap: widget.onTrackTap,
      onSelectionChanged: widget.onSelectionChanged,
      menuBuilder: (track) => [
        EditTrackTagsMenuAction.build(context: context, track: track),
      ],
      sorting: controller.sorting,
      onSortingChanged: controller.setSorting,
      onReorder: controller.sorting == TrackSorting.custom
        ? (oldIndex, newIndex) => controller.pagedTrackListController.moveTrack(oldIndex, newIndex)
        : null,
    );
  }

  Future<void> _openDirectory(BrowserController controller, String path) async {
    await controller.open(path);
    if (!mounted || controller.error != null) return;

    await controller.pagedTrackListController.pagination.loadUntilScrollable();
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