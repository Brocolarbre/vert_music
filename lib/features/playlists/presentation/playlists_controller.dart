import 'package:flutter/material.dart';
import 'package:vert_music/features/playlists/domain/playlist.dart';
import 'package:vert_music/features/playlists/domain/playlist_repository.dart';
import 'package:vert_music/features/playlists/domain/use_cases/create_playlist_use_case.dart';
import 'package:vert_music/features/playlists/domain/use_cases/edit_playlist_use_case.dart';

class PlaylistsController extends ChangeNotifier {
  final PlaylistRepository _playlistRepository;
  final CreatePlaylistUseCase _createPlaylistUseCase;
  final EditPlaylistUseCase _editPlaylistUseCase;

  Set<Playlist> _playlists = {};
  bool _isLoading = false;
  Object? _error;

  PlaylistsController({
    required this._playlistRepository,
    required this._createPlaylistUseCase,
    required this._editPlaylistUseCase,
  });

  Set<Playlist> get playlists => Set.unmodifiable(_playlists);
  bool get isLoading => _isLoading;
  Object? get error => _error;

  Playlist getPlaylistByName(String name) {
    return _playlists.firstWhere((playlist) => playlist.name == name);
  }

  Future<void> loadPlaylists() async {
    _isLoading = _playlists.isEmpty;
    _error = null;
    notifyListeners();

    try {
      _playlists = await _playlistRepository.getPlaylists();
    } catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPlaylist(Playlist playlist) async {
    return _runOperation(() => _createPlaylistUseCase.call(playlist));
  }

  Future<bool> editPlaylist(String playlist, Playlist newPlaylist) async {
    return _runOperation(() => _editPlaylistUseCase.call(playlist, newPlaylist));
  }

  Future<bool> removePlaylists(Set<String> playlists) async {
    if (_playlists.isEmpty) return Future.value(true);
    return _runOperation(() => _playlistRepository.removePlaylists(playlists));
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

    await loadPlaylists();
    return true;
  }
}