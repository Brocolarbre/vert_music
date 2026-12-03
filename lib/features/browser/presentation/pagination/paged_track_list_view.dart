import 'package:flutter/material.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/features/browser/presentation/pagination/paged_track_list_controller.dart';
import 'package:vert_music/localization/localization.g.dart';

class PagedTrackListView extends StatelessWidget {
  final PagedTrackListController controller;
  final Widget Function(BuildContext context) builder;

  final String emptyMessage;
  final String retryButtonText;

  const PagedTrackListView({
    super.key,
    required this.controller,
    required this.builder,
    required this.emptyMessage,
    required this.retryButtonText,
  });

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        if (controller.error != null && controller.tracks.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(t.tracksLoadError),
                const SizedBox(height: ApplicationDimensions.spacingSmall),
                FilledButton(
                  onPressed: controller.refresh,
                  child: Text(retryButtonText),
                ),
              ],
            ),
          );
        }
        if (controller.isPreparing && controller.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.isEmpty) {
          return Center(
            child: Text(emptyMessage),
          );
        }
        return CustomScrollView(
          controller: controller.pagination.scrollController,
          slivers: [
            builder(context),
            if (controller.error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(ApplicationDimensions.spacingMedium),
                  child: Column(
                    children: [
                      Text(t.tracksLoadError),
                      const SizedBox(height: ApplicationDimensions.spacingSmall),
                      FilledButton(
                        onPressed: controller.loadNextBatch,
                        child: Text(t.retry),
                      ),
                    ],
                  ),
                ),
              )
            else if (controller.isLoading)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(ApplicationDimensions.spacingMedium),
                  child: Center(
                    child: CircularProgressIndicator(),
                  )
                ),
              )
            else if (controller.tracks.isEmpty && !controller.hasMore)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(ApplicationDimensions.spacingLarge),
                  child: Center(
                    child: Text(emptyMessage),
                  )
                ),
              ),
          ],
        );
      },
    );
  }
}