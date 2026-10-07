import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/shared/features/track_browser/application/track_browser_controller.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:provider/provider.dart';
import 'track_item.dart';

class TrackBrowser extends StatelessWidget {
  final String path;
  final Function(Track track, TrackList tracks) onTrackTap;

  const TrackBrowser({
    super.key,
    required this.path,
    required this.onTrackTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => TrackBrowserController(
        trackRepository: context.read<TrackRepository>(),
        trackLoader: context.read<TrackLoader>(),
      )..initialize(path),
      child: _TrackBrowserView(
        onTrackTap: onTrackTap,
      ),
    );
  }
}

class _TrackBrowserView extends StatefulWidget {
  final Function(Track track, TrackList tracks) onTrackTap;

  const _TrackBrowserView({ required this.onTrackTap });

  @override
  State<StatefulWidget> createState() => _TrackBrowserViewState();
}

class _TrackBrowserViewState extends State<_TrackBrowserView> {
  late ScrollController _scrollController;

  Future<void> loadUntilScrollable() async {
    final controller = context.read<TrackBrowserController>();

    while (mounted) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) {
        return;
      }

      if (controller.isLoading) {
        continue;
      }

      final canLoadNextBatch = controller.tracks.length < controller.trackPaths.length;
      final isViewportFilled = _scrollController.position.maxScrollExtent > 0;

      if (!canLoadNextBatch || isViewportFilled) {
        return;
      }

      await controller.loadNextBatch();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadUntilScrollable();
    });
  }

  void _onScroll() {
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

    return ListView.builder(
      controller: _scrollController,
      itemCount: controller.tracks.length + (controller.isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < controller.tracks.length) {
          final track = controller.tracks[index];
          return TrackItem(
            track: track,
            onTap: () {
              widget.onTrackTap(track, TrackList(controller.tracks, index));
            }
          );
        } else {
          return const Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }
}