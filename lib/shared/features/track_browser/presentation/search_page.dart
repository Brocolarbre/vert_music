import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/track_list_view.dart';
import 'package:music_player/shared/features/track_browser/presentation/pagination/infinite_scroll_handler.dart';
import 'package:music_player/shared/features/track_browser/presentation/search_page_controller.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _textController;
  late final InfiniteScrollHandler _pagination;

  bool _paginationInitialized = false;

  @override
  void initState() {
    super.initState();
    
    _textController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_paginationInitialized) return;
    _paginationInitialized = true;

    final controller = context.read<SearchPageController>();

    _pagination = InfiniteScrollHandler(
      isLoading: () => controller.isLoading,
      hasMore: () => controller.hasMore,
      error: () => controller.error,
      loadNextBatch: controller.loadNextBatch,
    );
  }

  @override
  void dispose() {
    _textController.dispose();

    if (_paginationInitialized) {
      _pagination.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SearchPageController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                child: TextField(
                  controller: _textController,
                  decoration: InputDecoration(
                    hintText: 'Search',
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
                    hintStyle: TextStyle(color: Colors.grey.withAlpha(200)),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
            ),
            if (controller.query.trim().isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text('Search for a track.'),
                ),
              )
            else if (controller.error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Could not load tracks: ${controller.error}'),
                      const SizedBox(height: ApplicationDimensions.spacingSmall),
                      FilledButton(
                        onPressed: controller.loadNextBatch,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (!controller.hasResults)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text('No matching tracks found.'),
                ),
              )
            else ...[
              TrackListView(
                tracks: controller.tracks,
              ),
              if (controller.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              if (!controller.isLoading && !controller.hasMore && controller.tracks.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
                    child: Center(
                      child: Text('No tracks could be loaded.'),
                    ),
                  ),
                ),
            ]
          ],
        ),
      ),
    );
  }

  Future<void> _onSearchChanged(String query) async {
    final controller = context.read<SearchPageController>();
    await controller.search(query);

    if (!mounted) return;
    await _pagination.loadUntilScrollable();
  }
}