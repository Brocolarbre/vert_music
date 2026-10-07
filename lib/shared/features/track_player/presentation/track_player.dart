import 'dart:async';

import 'package:flutter/material.dart';
import 'package:music_player/core/track_loader/domain/track.dart';
import 'package:music_player/shared/features/track_player/domain/track_list.dart';
import 'package:music_player/shared/features/track_player/domain/track_player_service.dart';
import 'package:music_player/utils/time_utils.dart';
import 'package:provider/provider.dart';

class TrackPlayerProvider extends ChangeNotifier {
  final TrackPlayerService trackPlayerService;
  TrackList trackList = TrackList([], -1);
  int playProgress = 0;
  bool playing = false;
  bool seeking = false;
  late final StreamSubscription _progressSubscription;
  late final StreamSubscription _completeSubscription;

  TrackPlayerProvider({ required this.trackPlayerService }) {
    _progressSubscription = trackPlayerService.progressStream.listen((duration) {
      if (seeking) {
        return;
      }

      playProgress = duration.inMilliseconds;
      notifyListeners();
    });

    _completeSubscription = trackPlayerService.completeStream.listen((_) async {
      if (trackList.tracks.isEmpty) {
        return;
      }
      
      trackList.selectNextTrack();
      playProgress = 0;
      play();
    });
  }

  @override
  void dispose() {
    _progressSubscription.cancel();
    _completeSubscription.cancel();
    trackPlayerService.dispose();
    super.dispose();
  }

  Future<void> play() async {
    if (trackList.tracks.isEmpty) {
      return;
    }

    playing = true;
    notifyListeners();
    await trackPlayerService.play(trackList.getCurrentTrack());
  }

  Future<void> pause() async {
    playing = false;
    notifyListeners();
    await trackPlayerService.pause();
  }

  Future<void> setPlayProgress(int progress) async {
    playProgress = progress;
    notifyListeners();

    await trackPlayerService.setPlayProgress(progress);
    seeking = false;
    notifyListeners();
  }

  void setTrackList(TrackList trackList) {
    this.trackList = trackList;
    notifyListeners();
  }

  Future<void> nextTrack() async {
    if (trackList.tracks.isEmpty) {
      return;
    }

    trackList.selectNextTrack();

    playProgress = 0;
    playing = true;

    notifyListeners();

    await trackPlayerService.play(trackList.getCurrentTrack());
  }

  Future<void> previousTrack() async {
    if (trackList.tracks.isEmpty) {
      return;
    }

    trackList.selectPreviousTrack();

    playProgress = 0;
    playing = true;

    notifyListeners();
    await trackPlayerService.play(trackList.getCurrentTrack());
  }

  void updatePlayProgress(int progress) {
    playProgress = progress;
    notifyListeners();
  }

  void startSeeking() {
    seeking = true;
  }
}

class TrackPlayer extends StatefulWidget {
  final Track track;

  const TrackPlayer({super.key, required this.track});

  @override
  State<TrackPlayer> createState() => _TrackPlayerState();
}

class _TrackPlayerState extends State<TrackPlayer> {
  @override
  Widget build(BuildContext context) {
    final state = context.watch<TrackPlayerProvider>();
    Track currentTrack = state.trackList.getCurrentTrack();

    double sliderValue = currentTrack.metadata.duration > 0 ? (state.playProgress / currentTrack.metadata.duration).clamp(0.0, 1.0) : 0.0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  IconButton(
                    padding: EdgeInsets.all(0.0),
                    iconSize: 48.0,
                    icon: Icon(Icons.keyboard_arrow_down),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ],
              ),
              SizedBox(height: 50.0),
              Column(
                children: [
                  Card(
                    child: Padding(padding: EdgeInsets.all(10.0), child: currentTrack.metadata.image.isNotEmpty ?
                      Image.memory(currentTrack.metadata.image, width: 200, height: 200, errorBuilder: (context, error, stackTrace) { return Image.asset('assets/images/music_notes.png', width: 200, height: 200); },) :
                      Image.asset('assets/images/music_notes.png', width: 200, height: 200),
                    ),
                  ),
                  SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0),
                    child: Column(
                      children: [
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Text(
                            currentTrack.metadata.title,
                            style: TextStyle(
                              fontSize: 24
                            ),
                          ),
                        ),
                        SizedBox(height: 6.0),
                        Text(
                          currentTrack.metadata.artist,
                          style: TextStyle(
                            fontSize: 16
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        padding: EdgeInsets.all(0.0)
                      ),
                      child: Slider(
                        value: sliderValue,
                        onChangeStart: (value) {
                          state.startSeeking();
                        },
                        onChanged: (value) {
                          state.updatePlayProgress((value * currentTrack.metadata.duration).toInt());
                        },
                        onChangeEnd: (value) {
                          state.setPlayProgress((value * currentTrack.metadata.duration).toInt());
                        },
                      ), 
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(TimeUtils.timeToString(state.playProgress)),
                        Text(TimeUtils.timeToString(currentTrack.metadata.duration)),
                      ],
                    ),
                    SizedBox(height: 15.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        IconButton(
                          padding: EdgeInsets.all(0.0),
                          iconSize: 48.0,
                          icon: Icon(Icons.keyboard_double_arrow_left),
                          onPressed: () {
                            state.previousTrack();
                          },
                        ),
                        IconButton(
                          padding: EdgeInsets.all(0.0),
                          iconSize: 48.0,
                          icon: Icon(state.playing ? Icons.pause : Icons.play_arrow),
                          onPressed: () {
                            state.playing ? state.pause() : state.play();
                          },
                        ),
                        IconButton(
                          padding: EdgeInsets.all(0.0),
                          iconSize: 48.0,
                          icon: Icon(Icons.keyboard_double_arrow_right),
                          onPressed: () {
                            state.nextTrack();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 50.0),
            ],
          ),
        ),
      ),
    );
  }
}