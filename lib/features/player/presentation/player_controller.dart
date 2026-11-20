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

  int _playProgress = 0;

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

      _playProgress = duration.inMilliseconds;
      notifyListeners();
    });

    _durationSubscription = _playerService.durationStream.listen((duration) {
      _duration = duration;
      notifyListeners();
    });

    _completeSubscription = _playerService.completeStream.listen((_) async {
      if (_trackList.tracks.isEmpty) return;
      
      _trackList.selectNextTrack();
      _playProgress = 0;
      play();
    });
  }

  TrackList get trackList => _trackList;
  int get playProgress => _playProgress;
  bool get isPlaying => _isPlaying;
  Track? get currentTrack => _trackList.hasCurrentTrack ? _trackList.getCurrentTrack() : null;
  Duration get duration => _duration;

  @override
  void dispose() {
    _progressSubscription.cancel();
    _durationSubscription.cancel();
    _completeSubscription.cancel();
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
    _playProgress = 0;
    _trackList.currentTrack = -1;
    _duration = Duration.zero;

    notifyListeners();

    await _playerService.stop();
  }

  Future<void> seek(Duration position) async {
    final requestId = ++_seekRequestId;

    _playProgress = position.inMilliseconds;
    _isSeeking = true;
    notifyListeners();

    try {
      await _playerService.seek(position);
    } finally {
      if (requestId == _seekRequestId) {
        _isSeeking = false;
        notifyListeners();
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

    _playProgress = 0;

    notifyListeners();

    if (_isPlaying) {
      await _playerService.play(_trackList.getCurrentTrack());
    }
  }

  Future<void> previousTrack() async {
    if (_trackList.tracks.isEmpty) return;

    if (_playProgress >= Duration(seconds: 5).inMilliseconds) {
      await seek(Duration.zero);
      return;
    }

    _trackList.selectPreviousTrack();

    _playProgress = 0;

    notifyListeners();

    if (_isPlaying) {
      await _playerService.play(_trackList.getCurrentTrack());
    }
  }

  void updatePlayProgress(int progress) {
    _playProgress = progress;
    notifyListeners();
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