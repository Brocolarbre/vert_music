import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';
import 'package:vert_music/features/browser/domain/track_sorting.dart';
import 'package:vert_music/features/browser/domain/track_sorting_repository.dart';
import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_directory.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/library/loader/domain/loader_service.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/library/metadata/domain/metadata_repository.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/dynamic_playlists/domain/tag_filter.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist.dart';
import 'package:vert_music/features/dynamic_playlists/domain/dynamic_playlist_repository.dart';
import 'package:vert_music/features/dynamic_playlists/domain/use_cases/create_dynamic_playlist_use_case.dart';
import 'package:vert_music/features/dynamic_playlists/domain/use_cases/edit_dynamic_playlist_use_case.dart';
import 'package:vert_music/features/dynamic_playlists/presentation/tag_filtering_controller.dart';
import 'package:vert_music/features/tags/domain/tag.dart';
import 'package:vert_music/features/tags/domain/tag_repository.dart';

class DynamicPlaylistsController extends ChangeNotifier {
  final PermissionService _permissionService;
  final LoaderService _loaderService;
  final LibraryRepository _libraryRepository;
  final TagRepository _tagRepository;
  final DynamicPlaylistRepository _dynamicPlaylistRepository;
  final MetadataRepository _metadataRepository;
  final TrackSortingRepository _trackSortingRepository;
  final SettingsController _settingsController;
  final MusicDirectoryProvider _musicDirectoryProvider;

  final CreateDynamicPlaylistUseCase _createDynamicPlaylistUseCase;
  final EditDynamicPlaylistUseCase _editDynamicPlaylistUseCase;

  Set<Tag> _tags = {};
  Set<DynamicPlaylist> _dynamicPlaylists = {};

  bool _isLoading = true;
  Object? _error;

  TagFilteringController? _tagFilteringController;

  StreamSubscription<LibraryChanges>? _librarySubscription;

  DynamicPlaylistsController({
    required this._permissionService,
    required this._loaderService,
    required this._libraryRepository,
    required this._tagRepository,
    required this._dynamicPlaylistRepository,
    required this._metadataRepository,
    required this._trackSortingRepository,
    required this._settingsController,
    required this._musicDirectoryProvider,
    required this._createDynamicPlaylistUseCase,
    required this._editDynamicPlaylistUseCase,
  }) {
    _librarySubscription = _libraryRepository.changes.listen(_onLibraryChanged);
  }

  Set<Tag> get tags => Set.unmodifiable(_tags);
  Set<DynamicPlaylist> get dynamicPlaylists => Set.unmodifiable(_dynamicPlaylists);

  bool get isLoading => _isLoading;
  Object? get error => _error;

  TagFilteringController? get tagFilteringController => _tagFilteringController;

  List<Track> get tracks => _tagFilteringController?.tracks ?? const [];
  List<String> get matchingPaths => _tagFilteringController?.matchingPaths ?? const [];

  TrackSorting get sorting => _tagFilteringController?.sorting ?? TrackSorting.alphabeticalAscending;

  @override
  void dispose() {
    _tagFilteringController?.removeListener(_onFilteringChanged);
    _tagFilteringController?.dispose();

    _librarySubscription?.cancel();

    super.dispose();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _permissionService.requestAudioAccess();

      final results = await Future.wait([
        _libraryRepository.getDirectories(_musicDirectoryProvider.getMusicDirectory()),
        _tagRepository.getTags(),
        _tagRepository.getTracksTags(),
        _dynamicPlaylistRepository.getDynamicPlaylists(),
      ]);

      final trackDirectories = results[0] as LibraryDirectory;
      final tags = results[1] as Set<Tag>;
      final tracksTags = results[2] as Map<String, Set<Tag>>;
      final dynamicPlaylists = results[3] as Set<DynamicPlaylist>;

      final tagFilteringController = TagFilteringController(
        loaderService: _loaderService,
        metadataRepository: _metadataRepository,
        trackSortingRepository: _trackSortingRepository,
        loadBatchSize: _settingsController.settings.loadBatchSize,
        trackPaths: trackDirectories.allTracks,
        tracksTags: tracksTags,
      );

      _replaceFilteringController(tagFilteringController);

      _tags = tags;
      _dynamicPlaylists = dynamicPlaylists;
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setSorting(TrackSorting sorting) async {
    await _tagFilteringController?.setSorting(sorting);
  }

  Future<void> applyFilter(TagFilter filter) async {
    final tagFilteringController = _tagFilteringController;
    if (tagFilteringController == null) return;

    await tagFilteringController.applyFilter(filter);
  }

  DynamicPlaylist getDynamicPlaylistByName(String name) {
    return _dynamicPlaylists.firstWhere((playlist) => playlist.name == name);
  }

  Future<bool> createDynamicPlaylist(DynamicPlaylist dynamicPlaylist) async {
    return _runOperation(() => _createDynamicPlaylistUseCase.call(dynamicPlaylist));
  }

  Future<bool> editDynamicPlaylist(String dynamicPlaylist, DynamicPlaylist newDynamicPlaylist) async {
    return _runOperation(() => _editDynamicPlaylistUseCase.call(dynamicPlaylist, newDynamicPlaylist));
  }

  Future<bool> removeDynamicPlaylist(String dynamicPlaylist) async {
    if (_dynamicPlaylists.isEmpty) return Future.value(true);
    return _runOperation(() => _dynamicPlaylistRepository.removeDynamicPlaylist(dynamicPlaylist));
  }

  bool hasDynamicPlaylist(String name) => _dynamicPlaylists.any((dynamicPlaylist) => dynamicPlaylist.name == name);

  Future<void> reloadTags() async {
    final tagFilteringController = _tagFilteringController;
    if (_isLoading || tagFilteringController == null) return;

    final results = await Future.wait([
      _tagRepository.getTags(),
      _tagRepository.getTracksTags(),
      _dynamicPlaylistRepository.getDynamicPlaylists(),
    ]);
    if (tagFilteringController != _tagFilteringController) return;

    _tags = results[0] as Set<Tag>;
    tagFilteringController.updateTracksTags(results[1] as Map<String, Set<Tag>>);
    _dynamicPlaylists = results[2] as Set<DynamicPlaylist>;

    notifyListeners();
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

    _dynamicPlaylists = await _dynamicPlaylistRepository.getDynamicPlaylists();
    notifyListeners();

    return true;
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

  Future<void> _onLibraryChanged(LibraryChanges changes) async {
    final tagFilteringController = _tagFilteringController;
    if (_isLoading || tagFilteringController == null) return;

    try {
      final results = await Future.wait([
        _libraryRepository.getDirectories(_musicDirectoryProvider.getMusicDirectory()),
        _tagRepository.getTracksTags(),
      ]);

      if (tagFilteringController != _tagFilteringController) return;

      final directory = results[0] as LibraryDirectory;
      final tracksTags = results[1] as Map<String, Set<Tag>>;

      await tagFilteringController.updateLibrary(
        trackPaths: directory.allTracks,
        tracksTags: tracksTags,
        modified: changes.modified,
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to refresh after a library change: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }
}