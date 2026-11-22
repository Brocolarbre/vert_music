import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:music_player/features/favorites/presentation/favorites_controller.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/player/domain/track_list.dart';
import 'package:music_player/features/player/domain/player_service.dart';

class PlayerController extends ChangeNotifier {
  final PlayerService _playerService;
  final FavoritesController _favoritesController;

  TrackList _trackList = TrackList([], -1);

  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);

  bool _isPlaying = false;
  bool _isSeeking = false;

  Duration _duration = Duration.zero;
  int _seekRequestId = 0;

  late final StreamSubscription _progressSubscription;
  late final StreamSubscription<Duration> _durationSubscription;
  late final StreamSubscription _completeSubscription;

  PlayerController(this._playerService, this._favoritesController) {
    _progressSubscription = _playerService.progressStream.listen((duration) {
      if (_isSeeking) return;

      position.value = duration;
    });

    _durationSubscription = _playerService.durationStream.listen((duration) {
      _duration = duration;
      notifyListeners();
    });

    _completeSubscription = _playerService.completeStream.listen((_) async {
      if (_trackList.tracks.isEmpty) return;
      
      _trackList.selectNextTrack();
      position.value = Duration.zero;
      play();
    });
  }

  TrackList get trackList => _trackList;
  int get playProgress => position.value.inMilliseconds;
  bool get isPlaying => _isPlaying;
  Track? get currentTrack => _trackList.hasCurrentTrack ? _trackList.getCurrentTrack() : null;
  Duration get duration => _duration;

  @override
  void dispose() {
    _progressSubscription.cancel();
    _durationSubscription.cancel();
    _completeSubscription.cancel();

    position.dispose();

    _playerService.dispose();

    super.dispose();
  }

  Future<void> play() async {
    if (_trackList.tracks.isEmpty) return;

    _isPlaying = true;
    notifyListeners();
    await _playerService.play(_trackList.getCurrentTrack());
  }

  Future<void> pause() async {
    _isPlaying = false;
    notifyListeners();
    await _playerService.pause();
  }

  Future<void> stop() async {
    _isPlaying = false;
    position.value = Duration.zero;
    _trackList.deselectTrack();
    _duration = Duration.zero;

    notifyListeners();

    await _playerService.stop();
  }

  Future<void> seek(Duration newPosition) async {
    final requestId = ++_seekRequestId;

    position.value = newPosition;
    _isSeeking = true;

    try {
      await _playerService.seek(newPosition);
    } finally {
      if (requestId == _seekRequestId) {
        _isSeeking = false;
      }
    }
  }

  void setTrackList(TrackList trackList) {
    _trackList = trackList;
    notifyListeners();
  }

  Future<void> nextTrack() async {
    if (_trackList.tracks.isEmpty) return;

    _trackList.selectNextTrack();

    position.value = Duration.zero;

    notifyListeners();

    if (_isPlaying) {
      await _playerService.play(_trackList.getCurrentTrack());
    }
  }

  Future<void> previousTrack() async {
    if (_trackList.tracks.isEmpty) return;

    if (position.value >= const Duration(seconds: 5)) {
      await seek(Duration.zero);
      return;
    }

    _trackList.selectPreviousTrack();

    position.value = Duration.zero;

    notifyListeners();

    if (_isPlaying) {
      await _playerService.play(_trackList.getCurrentTrack());
    }
  }

  void updatePlayProgress(int progress) {
    position.value = Duration(milliseconds: progress);
  }

  void startSeeking() {
    _isSeeking = true;
  }

  Future<void> toggleFavorite() async {
    if (_trackList.tracks.isEmpty) return;

    final track = _trackList.getCurrentTrack();
    await _favoritesController.toggleFavorite(track.path);

    notifyListeners();
  }
}