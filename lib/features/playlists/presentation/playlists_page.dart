import 'package:flutter/material.dart';
import 'package:music_player/core/playlists_repository/domain/playlist.dart';
import 'package:music_player/core/playlists_repository/domain/playlists_repository.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/features/playlists/presentation/playlist_page.dart';
import 'package:music_player/shared/features/track_browser/domain/collection_item_data.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection_grid_view.dart';
import 'package:music_player/utils/constants/application_paths.dart';
import 'package:provider/provider.dart';

class PlaylistsPage extends StatefulWidget {
  const PlaylistsPage({super.key});

  @override
  State<PlaylistsPage> createState() => _PlaylistsPageState();
}

class _PlaylistsPageState extends State<PlaylistsPage> {
  List<Track> _tracks = [];
  List<Playlist> _playlists = [];

  bool _isLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final trackRepository = context.read<TrackRepository>();
      final trackLoader = context.read<TrackLoader>();
      final playlistsRepository = context.read<PlaylistsRepository>();

      final results = await Future.wait([
        playlistsRepository.getPlaylists(),
        trackRepository.getTracks(ApplicationPaths.musicDirectory),
      ]);

      final tagPlaylists = results[0] as List<Playlist>;
      final paths = results[1] as List<String>;

      final tracks = await trackLoader.loadTracks(paths);

      if (!mounted) return;

      setState(() {
        _tracks = tracks;
        _playlists = tagPlaylists;

        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CollectionGridView(
        collections: _playlists.map(
          (playlist) => CollectionItemData(
            title: playlist.name,
            subtitle: '${playlist.tracks.length} tracks',
            icon: Icons.format_list_bulleted,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => PlaylistPageController(
                      trackLoader: context.read<TrackLoader>(),
                    ),
                    child: PlaylistPage(
                      playlist: playlist,
                    ),
                  ),
                ),
              );
            },
          )).toList(),
      ),
    );
  }
}