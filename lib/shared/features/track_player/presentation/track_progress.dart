import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player_controller.dart';
import 'package:music_player/theme/tokens/application_colors.dart';
import 'package:music_player/utils/time_utils.dart';
import 'package:provider/provider.dart';

class TrackProgress extends StatelessWidget {
  const TrackProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TrackPlayerController>();
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(color: ApplicationColors.white.withValues(alpha: ApplicationColors.opacityStrong));

    final currentTrack = state.trackList.getCurrentTrack();
    final duration = currentTrack.metadata.duration;

    final sliderValue = duration > 0 ? (state.playProgress / duration).clamp(0.0, 1.0) : 0.0;
  
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            padding: EdgeInsets.all(0.0),
            thumbColor: ApplicationColors.white.withValues(alpha: 1.0),
            activeTrackColor: ApplicationColors.white,
            inactiveTrackColor: ApplicationColors.white.withValues(alpha: ApplicationColors.opacitySubtle),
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
              state.seek(Duration(milliseconds: (value * currentTrack.metadata.duration).toInt()));
            },
          ), 
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              TimeUtils.timeToString(state.playProgress),
              style: textStyle,
            ),
            Text(
              TimeUtils.timeToString(currentTrack.metadata.duration),
              style: textStyle,
            ),
          ],
        ),
      ],
    );
  }
}