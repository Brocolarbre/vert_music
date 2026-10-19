import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/features/tag_playlists/domain/tag_filter.dart';
import 'package:music_player/features/tag_playlists/domain/tag_filtering.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_preset.dart';
import 'package:music_player/shared/features/track_browser/presentation/track_list_view.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/widgets/tag_selection_view.dart';
import 'package:music_player/utils/constants/application_paths.dart';
import 'package:provider/provider.dart';

class TagPlaylistsPage extends StatefulWidget {
  const TagPlaylistsPage({super.key});

  @override
  State<TagPlaylistsPage> createState() => _TagPlaylistsPageState();
}

class _TagPlaylistsPageState extends State<TagPlaylistsPage> {
  List<TrackTag> _tags = [];
  List<Track> _tracks = [];

  final Set<String> _selectedTags = {};

  TagMatchMode _matchMode = TagMatchMode.all;
  TagPlaylistPreset? _activePlaylist;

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
      final repository = context.read<TrackRepository>();
      final loader = context.read<TrackLoader>();
      final tagsService = context.read<TrackTagsService>();

      final results = await Future.wait([
        tagsService.getTags(),
        repository.getTracks(ApplicationPaths.musicDirectory),
      ]);

      final tags = results[0] as List<TrackTag>;
      final paths = results[1] as List<String>;

      final tracks = await loader.loadTracks(paths);

      if (!mounted) return;

      setState(() {
        _tags = tags;
        _tracks = tracks;

        _selectedTags.removeWhere(
          (name) => !tags.any((tag) => tag.name == name),
        );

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

  TagFilter get _currentFilter {
    final playlist = _activePlaylist;

    return TagFilter(
      tags: playlist?.tagNames ?? _selectedTags.toSet(),
      mode: playlist?.matchMode ?? _matchMode,
    );
  }

  List<Track> get _filteredTracks {
    return filterTracks(_tracks, _currentFilter);
  }

  void _toggleTag(String tagName) {
    setState(() {
      if (!_selectedTags.remove(tagName)) {
        _selectedTags.add(tagName);
      }

      _activePlaylist = null;
    });
  }

  void _createPlaylist() {
    if (_selectedTags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one tag to create a playlist.'),
        ),
      );
      return;
    }

    setState(() {
      _activePlaylist = TagPlaylistPreset(
        name: _selectedTags.join(' + '),
        tagNames: Set<String>.unmodifiable(_selectedTags),
        matchMode: _matchMode,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Playlist "${_activePlaylist!.name}" created.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTracks = _filteredTracks;
    final playlist = _activePlaylist;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8.0,
              vertical: 4.0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    playlist == null
                      ? 'Choose tags for your playlist'
                      : playlist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Reload tags and tracks',
                  onPressed: _isLoading ? null : _loadData,
                  icon: const Icon(Icons.refresh),
                ),
                FilledButton(
                  onPressed: _isLoading ? null : _createPlaylist,
                  child: const Text('Create playlist'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: SegmentedButton<TagMatchMode>(
              segments: const [
                ButtonSegment(
                  value: TagMatchMode.all,
                  label: Text('All tags'),
                  icon: Icon(Icons.filter_list),
                ),
                ButtonSegment(
                  value: TagMatchMode.any,
                  label: Text('Any tag'),
                  icon: Icon(Icons.filter_alt),
                ),
              ],
              selected: {_matchMode},
              onSelectionChanged: _isLoading
                  ? null
                  : (selection) {
                      setState(() {
                        _matchMode = selection.first;
                        _activePlaylist = null;
                      });
                    },
            ),
          ),
          SizedBox(
            height: 100.0,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? const SizedBox.shrink()
                    : TagSelectionView(
                        tags: _tags,
                        selectedTags: _selectedTags,
                        onToggle: _toggleTag,
                      ),
          ),
          const Divider(height: 1.0),
          Expanded(
            child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Could not load tracks: $_error'),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: _loadData,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  )
                : filteredTracks.isEmpty
                    ? const Center(
                        child: Text('No tracks match the selected tags.'),
                      )
                    : CustomScrollView(
                        slivers: [
                          TrackListView(
                            tracks: filteredTracks,
                            onTrackTap: (track, trackList) {
                              final player = context.read<TrackPlayerProvider>();

                              player.setTrackList(trackList);
                              player.play();

                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => TrackPlayer(
                                    track: track,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
          ),
        ],
      ),
    );
  }
}