import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/collection/track_list_view.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:music_player/features/browser/presentation/controllers/search_page_controller.dart';
import 'package:music_player/core/theme/dimensions.dart';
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
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: _onSearchChanged,
                ),
              ),
            ),
            if (_textController.text.trim().isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text('Search for a track.'),
                ),
              )
            else ...[
              PagedTrackListView(
                controller: controller.pagedTrackListController,
                builder: (context) {
                  return TrackListView(
                    tracks: controller.tracks,
                  );
                },
                emptyMessage: 'No matching tracks found.',
                loadingErrorMessage: 'Could not load matching tracks',
                retryButtonText: 'Retry',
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
  }
}