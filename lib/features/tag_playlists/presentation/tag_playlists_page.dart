import 'package:flutter/material.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_filter.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlist.dart';
import 'package:music_player/core/tag_playlists_repository/domain/tag_playlists_repository.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/core/track_loader/domain/track_loader.dart';
import 'package:music_player/core/track_repository/domain/track_repository.dart';
import 'package:music_player/core/track_tags/domain/track_tag.dart';
import 'package:music_player/core/track_tags/domain/track_tags_service.dart';
import 'package:music_player/features/tag_playlists/domain/tag_filtering.dart';
import 'package:music_player/shared/features/track_browser/presentation/collection/track_list_view.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/shared/widgets/label/label_editor.dart';
import 'package:music_player/shared/widgets/tag/tag_selection_view.dart';
import 'package:music_player/utils/color_utils.dart';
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
  List<TagPlaylist> _tagPlaylists = [];

  Set<String> _selectedTags = {};
  TagMatchMode _selectedMatchMode = TagMatchMode.all;
  String? _activePlaylist;

  bool _isCreatingTagPlaylist = false;
  bool _isEditingTagPlaylist = false;

  bool _isLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredTracks = _getFilteredTracks();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              children: [
                if (!_isCreatingTagPlaylist && !_isEditingTagPlaylist) ...[
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            hint: const Text('Select a playlist'),
                            value: _activePlaylist,
                            items: _tagPlaylists.map((tagPlaylist) {
                              return DropdownMenuItem<String>(
                                value: tagPlaylist.name,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12.0,
                                      height: 12.0,
                                      decoration: BoxDecoration(
                                        color: ColorUtils.hexadecimalToColor(
                                          tagPlaylist.color,
                                        ),
                                        borderRadius: BorderRadius.circular(2.0),
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    Expanded(
                                      child: Text(
                                        tagPlaylist.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: _isLoading
                                ? null
                                : (tagPlaylistName) {
                                    if (tagPlaylistName == null) return;

                                    final tagPlaylist = _getTagPlaylistFromName(tagPlaylistName);

                                    setState(() {
                                      _selectedTags = Set.from(tagPlaylist.filter.tags);
                                      _selectedMatchMode = tagPlaylist.filter.mode;
                                      _activePlaylist = tagPlaylistName;
                                    });
                                  },
                          ),
                        ),
                        if (_activePlaylist != null) ...[
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              _removeTagPlaylist(_activePlaylist!);
                            },
                            icon: Icon(Icons.delete),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            onPressed: () {
                              setState(() {
                                _isEditingTagPlaylist = true;
                              });
                            },
                            icon: Icon(Icons.edit),
                          ),
                        ],
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            setState(() {
                              _isCreatingTagPlaylist = true;
                            });
                          },
                    child: const Text('Create playlist'),
                  ),
                ] else
                  Expanded(
                    child: LabelEditor(
                      onConfirm: (name, color) async {
                        if (_isCreatingTagPlaylist) {
                          await _createTagPlaylist(
                            name,
                            color,
                            TagFilter(
                              tags: Set<String>.unmodifiable(_selectedTags),
                              mode: _selectedMatchMode,
                            ),
                          );
                        } else {
                          await _editTagPlaylist(
                            _activePlaylist!,
                            name,
                            color,
                            TagFilter(
                              tags: Set<String>.unmodifiable(_selectedTags),
                              mode: _selectedMatchMode,
                            ),
                          );
                        }

                        if (!mounted) return;

                        setState(() {
                          _isCreatingTagPlaylist = false;
                          _isEditingTagPlaylist = false;
                        });
                      },
                      onCancel: () {
                        setState(() {
                          if (_isEditingTagPlaylist) {
                            final tagPlaylist = _getTagPlaylistFromName(
                              _activePlaylist!,
                            );

                            _selectedTags = Set.from(tagPlaylist.filter.tags);
                            _selectedMatchMode = tagPlaylist.filter.mode;
                          }

                          _isCreatingTagPlaylist = false;
                          _isEditingTagPlaylist = false;
                        });
                      },
                      name: _isEditingTagPlaylist ? _activePlaylist! : null,
                      color: _isEditingTagPlaylist
                          ? ColorUtils.hexadecimalToColor(_getTagPlaylistFromName(_activePlaylist!).color)
                          : null,
                      hint: 'Tag playlist name',
                    ),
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
              selected: {_selectedMatchMode},
              onSelectionChanged: _isLoading
                  ? null
                  : (selection) {
                      setState(() {
                        _selectedMatchMode = selection.first;
                        if (!_isEditingTagPlaylist) {
                          _activePlaylist = null;
                        }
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
                          final player = context.read<TrackPlayerController>();

                          player.setTrackList(trackList);
                          player.play();

                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TrackPlayer(track: track),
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

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final trackRepository = context.read<TrackRepository>();
      final trackLoader = context.read<TrackLoader>();
      final trackTagsService = context.read<TrackTagsService>();
      final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();

      final results = await Future.wait([
        trackTagsService.getTags(),
        tagPlaylistsRepository.getTagPlaylists(),
        trackRepository.getTracks(ApplicationPaths.musicDirectoryPath),
      ]);

      final tags = results[0] as List<TrackTag>;
      final tagPlaylists = results[1] as List<TagPlaylist>;
      final paths = results[2] as List<String>;

      final tracks = await trackLoader.loadTracks(paths);

      if (!mounted) return;

      setState(() {
        _tags = tags;
        _tracks = tracks;
        _tagPlaylists = tagPlaylists;

        _selectedTags.removeWhere((name) => !tags.any((tag) => tag.name == name));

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

  List<Track> _getFilteredTracks() {
    final filter = TagFilter(tags: _selectedTags, mode: _selectedMatchMode);

    return filterTracks(_tracks, filter);
  }

  void _toggleTag(String tagName) {
    setState(() {
      if (!_selectedTags.remove(tagName)) {
        _selectedTags.add(tagName);
      }

      if (!_isEditingTagPlaylist) {
        _activePlaylist = null;
      }
    });
  }

  TagPlaylist _getTagPlaylistFromName(String name) {
    return _tagPlaylists.firstWhere((tagPlaylist) => tagPlaylist.name == name);
  }

  Future<void> _createTagPlaylist(String name, Color color, TagFilter filter) async {
    final normalizedName = name.trim();

    if (normalizedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playlist name cannot be empty.')),
      );
      return;
    }

    if (_tagPlaylists.any((tagPlaylist) => tagPlaylist.name == normalizedName)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A playlist with this name already exists.'),
        ),
      );
      return;
    }

    if (_selectedTags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one tag to create a playlist.'),
        ),
      );
      return;
    }

    final tagPlaylist = TagPlaylist(
      name: normalizedName,
      color: ColorUtils.colorToHexadecimal(color),
      filter: filter,
    );

    final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();
    await tagPlaylistsRepository.createTagPlaylist(tagPlaylist);

    if (!mounted) return;

    final updatedTagPlaylists = await tagPlaylistsRepository.getTagPlaylists();
    setState(() {
      _activePlaylist = tagPlaylist.name;
      _tagPlaylists = updatedTagPlaylists;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Playlist "${tagPlaylist.name}" created.')),
    );
  }

  Future<void> _editTagPlaylist(String name, String newName, Color newColor, TagFilter newFilter) async {
    final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();
    final normalizedName = newName.trim();

    if (normalizedName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Playlist name cannot be empty.')),
      );
      return;
    }

    if (_tagPlaylists.any((tagPlaylist) => tagPlaylist.name == normalizedName && tagPlaylist.name != name)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A playlist with this name already exists.'),
        ),
      );
      return;
    }

    await tagPlaylistsRepository.editTagPlaylist(
      _getTagPlaylistFromName(name),
      TagPlaylist(
        name: normalizedName,
        color: ColorUtils.colorToHexadecimal(newColor),
        filter: newFilter,
      ),
    );

    if (!mounted) return;

    final updatedTagPlaylists = await tagPlaylistsRepository.getTagPlaylists();

    if (!mounted) return;

    setState(() {
      _tagPlaylists = updatedTagPlaylists;
      _activePlaylist = normalizedName;
    });
  }

  Future<void> _removeTagPlaylist(String name) async {
    final tagPlaylistsRepository = context.read<TagPlaylistsRepository>();
    await tagPlaylistsRepository.removeTagPlaylist(_getTagPlaylistFromName(name));

    if (!mounted) return;

    final updatedTagPlaylists = await tagPlaylistsRepository.getTagPlaylists();
    setState(() {
      _activePlaylist = null;
      _tagPlaylists = updatedTagPlaylists;
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Playlist $name removed.')));
  }
}