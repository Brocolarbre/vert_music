import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_view.dart';
import 'package:provider/provider.dart';

class PlaylistPageController extends ChangeNotifier {
  final TrackLoader trackLoader;

  final List<Track> _tracks = [];

  List<Track> get tracks => _tracks;

  PlaylistPageController({
    required this.trackLoader,
  });

  Future<void> loadTracks(List<String> tracks) async {
    final loadedTracks = await trackLoader.loadTracks(tracks);

    _tracks.clear();
    _tracks.addAll(loadedTracks);
    
    notifyListeners();
  }
}

class PlaylistPage extends StatefulWidget {
  final Playlist playlist;

  const PlaylistPage({
    super.key,
    required this.playlist,
  });

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  @override
  void initState() {
    super.initState();
    _loadTracks();
  }

  void _loadTracks() {
    context.read<PlaylistPageController>().loadTracks(widget.playlist.tracks.toList());
  }

  @override
  Widget build(BuildContext context) {
    final PlaylistPageController state = context.watch<PlaylistPageController>();

    return SafeArea(
      child: TrackListView(
        tracks: state.tracks,
      ),
    );
  }
}