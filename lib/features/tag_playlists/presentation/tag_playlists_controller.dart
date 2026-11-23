import 'package:flutter/material.dart';
import 'package:music_player/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:music_player/core/utils/files.dart';
import 'package:music_player/features/library/library/domain/library_directory.dart';
import 'package:music_player/features/library/library/domain/library_repository.dart';
import 'package:music_player/features/library/loader/domain/loader_service.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/tag_playlists/domain/tag_filter.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist.dart';
import 'package:music_player/features/tag_playlists/domain/tag_playlist_repository.dart';
import 'package:music_player/features/tag_playlists/domain/use_cases/create_tag_playlist_use_case.dart';
import 'package:music_player/features/tag_playlists/domain/use_cases/edit_tag_playlist_use_case.dart';
import 'package:music_player/features/tag_playlists/presentation/tag_filtering_controller.dart';
import 'package:music_player/features/tags/domain/tag.dart';
import 'package:music_player/features/tags/domain/tag_repository.dart';
import 'package:permission_handler/permission_handler.dart';

class TagPlaylistsController extends ChangeNotifier {
  final PermissionService _permissionService;
  final LoaderService _loaderService;
  final LibraryRepository _libraryRepository;
  final TagRepository _tagRepository;
  final TagPlaylistRepository _tagPlaylistRepository;
  final SettingsController _settingsController;
  final MusicDirectoryProvider _musicDirectoryProvider;

  final CreateTagPlaylistUseCase _createTagPlaylistUseCase;
  final EditTagPlaylistUseCase _editTagPlaylistUseCase;

  Set<Tag> _tags = {};
  Set<TagPlaylist> _tagPlaylists = {};

  bool _isLoading = true;
  Object? _error;

  TagFilteringController? _tagFilteringController;

  TagPlaylistsController({
    required this._permissionService,
    required this._loaderService,
    required this._libraryRepository,
    required this._tagRepository,
    required this._tagPlaylistRepository,
    required this._settingsController,
    required this._musicDirectoryProvider,
    required this._createTagPlaylistUseCase,
    required this._editTagPlaylistUseCase,
  });

  Set<Tag> get tags => Set.unmodifiable(_tags);
  Set<TagPlaylist> get tagPlaylists => Set.unmodifiable(_tagPlaylists);

  bool get isLoading => _isLoading;
  Object? get error => _error;

  TagFilteringController? get tagFilteringController => _tagFilteringController;

  List<Track> get tracks => _tagFilteringController?.tracks ?? const [];
  List<String> get matchingPaths => _tagFilteringController?.matchingPaths ?? const [];

  @override
  void dispose() {
    _tagFilteringController?.removeListener(_onFilteringChanged);
    _tagFilteringController?.dispose();

    super.dispose();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _permissionService.request(Permission.audio);

      final results = await Future.wait([
        _libraryRepository.getDirectories(_musicDirectoryProvider.getMusicDirectory()),
        _tagRepository.getTags(),
        _tagRepository.getTracksTags(),
        _tagPlaylistRepository.getTagPlaylists(),
      ]);

      final trackDirectories = results[0] as LibraryDirectory;
      final tags = results[1] as Set<Tag>;
      final tracksTags = results[2] as Map<String, Set<Tag>>;
      final tagPlaylists = results[3] as Set<TagPlaylist>;

      final tagFilteringController = TagFilteringController(
        loaderService: _loaderService,
        settingsController: _settingsController,
        trackPaths: trackDirectories.allTracks,
        tracksTags: tracksTags,
      );

      _replaceFilteringController(tagFilteringController);

      _tags = tags;
      _tagPlaylists = tagPlaylists;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _replaceFilteringController(TagFilteringController controller) {
    _tagFilteringController?.removeListener(_onFilteringChanged);
    _tagFilteringController?.dispose();

    _tagFilteringController = controller;
    controller.addListener(_onFilteringChanged);
  }

  void _onFilteringChanged() {
    notifyListeners();
  }

  Future<void> applyFilter(TagFilter filter) async {
    final controller = _tagFilteringController;
    if (controller == null) return;

    await controller.applyFilter(filter);
  }

  TagPlaylist getTagPlaylistByName(String name) {
    return _tagPlaylists.firstWhere((playlist) => playlist.name == name);
  }

  Future<bool> createTagPlaylist(TagPlaylist tagPlaylist) async {
    return _runOperation(() => _createTagPlaylistUseCase.call(tagPlaylist));
  }

  Future<bool> editTagPlaylist(String tagPlaylist, TagPlaylist newTagPlaylist) async {
    return _runOperation(() => _editTagPlaylistUseCase.call(tagPlaylist, newTagPlaylist));
  }

  Future<bool> removeTagPlaylist(String tagPlaylist) async {
    if (_tagPlaylists.isEmpty) return Future.value(true);
    return _runOperation(() => _tagPlaylistRepository.removeTagPlaylist(tagPlaylist));
  }

  Future<bool> _runOperation(Future<void> Function() operation) async {
    _error = null;
    notifyListeners();

    try {
      await operation();
    } catch (error) {
      _error = error;
      notifyListeners();
      return false;
    }

    _tagPlaylists = await _tagPlaylistRepository.getTagPlaylists();
    return true;
  }
}