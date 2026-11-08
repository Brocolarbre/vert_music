import 'package:flutter/material.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/track_batch_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_section.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_context_extension.dart';
import 'package:provider/provider.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  TrackBatchLoader? _loader;

  late final InfiniteScrollHandler _pagination;

  bool _paginationInitialized = false;
  bool _isInitializing = true;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_paginationInitialized) return;
    _paginationInitialized = true;

    _pagination = InfiniteScrollHandler(
      isLoading: () => _isInitializing || (_loader?.isLoading ?? false),
      hasMore: () => _loader?.hasMore ?? false,
      error: () => _error ?? _loader?.error,
      loadNextBatch: _loadNextBatch,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _initialize();
      }
    });
  }

  @override
  void dispose() {
    _pagination.dispose();
    _loader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loader = _loader;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: SafeArea(
        child: Builder(
          builder: (context) {
            if (_isInitializing) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (_error != null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load favorites: $_error'),
                    const SizedBox(height: 8.0),
                    FilledButton(
                      onPressed: _initialize,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (loader == null || loader.tracksToLoad.isEmpty) {
              return const Center(
                child: Text('No favorite tracks found.'),
              );
            }

            return AnimatedBuilder(
              animation: loader,
              builder: (context, _) {
                return CustomScrollView(
                  controller: _pagination.scrollController,
                  slivers: [
                    TrackListSection(
                      trackPaths: loader.tracksToLoad.toSet(),
                      tracks: loader.tracks,
                      onTrackTap: context.openTrackPlayer,
                    ),
                    if (loader.error != null)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Text(
                                'Could not load tracks: ${loader.error}',
                              ),
                              const SizedBox(height: 8),
                              FilledButton(
                                onPressed: loader.loadNextBatch,
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      )
                    else if (loader.isLoading)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                      )
                    else if (loader.tracks.isEmpty && !loader.hasMore)
                      const SliverToBoxAdapter(
                        child: Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Text(
                              'No favorite tracks could be loaded.',
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _initialize() async {
    if (!mounted) return;

    setState(() {
      _isInitializing = true;
      _error = null;
    });

    try {
      final favoritesService = context.read<TrackFavoritesService>();
      final settingsService = context.read<SettingsService>();
      final trackLoader = context.read<TrackLoader>();

      final favorites = await favoritesService.getFavorites();
      final settings = await settingsService.getSettings();

      if (!mounted) return;

      final loader = TrackBatchLoader(
        tracksToLoad: favorites.toList()..sort(),
        batchSize: settings.loadBatchSize,
        trackLoader: trackLoader,
      );

      setState(() {
        _loader?.dispose();
        _loader = loader;
        _isInitializing = false;
      });

      await loader.loadNextBatch();

      if (!mounted) return;

      await _pagination.loadUntilScrollable();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _isInitializing = false;
      });
    }
  }

  Future<void> _loadNextBatch() async {
    await _loader?.loadNextBatch();
  }
}