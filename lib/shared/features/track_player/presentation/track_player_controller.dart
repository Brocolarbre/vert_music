import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:music_player/core/track_favorites/application/track_favorites_controller.dart';
import 'package:music_player/core/track_favorites/domain/track_favorites_service.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:music_player/shared/features/track_player/domain/track_player_service.dart';

class TrackPlayerController extends ChangeNotifier {
  final TrackPlayerService trackPlayerService;
  final TrackFavoritesController trackFavoritesController;

  TrackList _trackList = TrackList([], -1);
  bool isFullPlayerOpen = false;

  int _playProgress = 0;

  bool _isPlaying = false;
  bool _isSeeking = false;

  late final StreamSubscription _progressSubscription;
  late final StreamSubscription _completeSubscription;

  TrackPlayerController({
    required this.trackPlayerService,
    required this.trackFavoritesController,
  }) {
    _progressSubscription = trackPlayerService.progressStream.listen((duration) {
      if (_isSeeking) {
        return;
      }

      _playProgress = duration.inMilliseconds;
      notifyListeners();
    });

    _completeSubscription = trackPlayerService.completeStream.listen((_) async {
      if (_trackList.tracks.isEmpty) {
        return;
      }
      
      _trackList.selectNextTrack();
      _playProgress = 0;
      play();
    });
  }

  TrackList get trackList => _trackList;
  int get playProgress => _playProgress;
  bool get isPlaying => _isPlaying;

  @override
  void dispose() {
    _progressSubscription.cancel();
    _completeSubscription.cancel();
    trackPlayerService.dispose();
    super.dispose();
  }

  Future<void> play() async {
    if (_trackList.tracks.isEmpty) {
      return;
    }

    _isPlaying = true;
    notifyListeners();
    await trackPlayerService.play(_trackList.getCurrentTrack());
  }

  Future<void> pause() async {
    _isPlaying = false;
    notifyListeners();
    await trackPlayerService.pause();
  }

    Future<void> stop() async {
    _isPlaying = false;
    _playProgress = 0;
    _trackList.currentTrack = -1;

    notifyListeners();

    await trackPlayerService.stop();
  }

  Future<void> setPlayProgress(int progress) async {
    _playProgress = progress;
    notifyListeners();

    await trackPlayerService.setPlayProgress(progress);
    _isSeeking = false;
    notifyListeners();
  }

  void setTrackList(TrackList trackList) {
    _trackList = trackList;
    notifyListeners();
  }

  Future<void> nextTrack() async {
    if (_trackList.tracks.isEmpty) {
      return;
    }

    _trackList.selectNextTrack();

    _playProgress = 0;

    notifyListeners();

    if (_isPlaying) {
      await trackPlayerService.play(_trackList.getCurrentTrack());
    }
  }

  Future<void> previousTrack() async {
    if (_trackList.tracks.isEmpty) {
      return;
    }

    _trackList.selectPreviousTrack();

    _playProgress = 0;

    notifyListeners();

    if (_isPlaying) {
      await trackPlayerService.play(_trackList.getCurrentTrack());
    }
  }

  void updatePlayProgress(int progress) {
    _playProgress = progress;
    notifyListeners();
  }

  void startSeeking() {
    _isSeeking = true;
  }

  void setFullPlayerVisibility(bool visible) {
    isFullPlayerOpen = visible;
    notifyListeners();
  }

  Future<void> toggleFavorite() async {
    if (_trackList.tracks.isEmpty) return;

    final track = _trackList.getCurrentTrack();
    await trackFavoritesController.toggleFavorite(track.path);

    notifyListeners();
  }
}