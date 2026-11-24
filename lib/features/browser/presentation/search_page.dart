import 'package:flutter/material.dart';
import 'package:music_player/features/browser/presentation/collection/track_list_view.dart';
import 'package:music_player/features/browser/presentation/pagination/paged_track_list_view.dart';
import 'package:music_player/features/browser/presentation/controllers/search_page_controller.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';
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
    final t = Translations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.search),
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
            ),
            if (_textController.text.trim().isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(t.searchHint),
                ),
              )
            else ...[
              PagedTrackListView(
                controller: searchPageController.pagedTrackListController,
                builder: (context) {
                  return TrackListView(
                    tracks: searchPageController.tracks,
                  );
                },
                emptyMessage: t.searchEmptyResult,
                retryButtonText: t.retry,
              ),
            ]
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