import 'package:flutter/material.dart';
import 'package:music_player/features/player/presentation/controllers/player_controller.dart';
import 'package:music_player/core/theme/colors.dart';
import 'package:music_player/core/utils/time_converter.dart';
import 'package:provider/provider.dart';

class PlaybackProgress extends StatelessWidget {
  const PlaybackProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final playerController = context.read<PlayerController>();

    return ValueListenableBuilder<Duration>(
      valueListenable: playerController.position,
      builder: (context, position, child) {
        final currentTrack = playerController.currentTrack;

        if (currentTrack == null) {
          return const SizedBox.shrink();
        }

        final duration = context.select<PlayerController, Duration>(
          (player) => player.duration,
        );

        final durationMilliseconds = duration.inMilliseconds;        
        final sliderValue = durationMilliseconds > 0 ? (position.inMilliseconds / durationMilliseconds).clamp(0.0, 1.0) : 0.0;

        final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(color: ApplicationColors.white.withValues(alpha: ApplicationColors.opacityStrong));

        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                padding: EdgeInsets.zero,
                thumbColor: ApplicationColors.white,
                activeTrackColor: ApplicationColors.white,
                inactiveTrackColor: ApplicationColors.white.withValues(alpha: ApplicationColors.opacitySubtle),
              ),
              child: Slider(
                value: sliderValue,
                onChangeStart: (value) {
                  playerController.startSeeking();
                },
                onChanged: (value) {
                  playerController.updatePlaybackProgress((value * durationMilliseconds).toInt());
                },
                onChangeEnd: (value) {
                  playerController.seek(Duration(milliseconds: (value * durationMilliseconds).toInt()));
                },
              ), 
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  TimeConverter.timeToString(position.inMilliseconds),
                  style: textStyle,
                ),
                Text(
                  TimeConverter.timeToString(durationMilliseconds),
                  style: textStyle,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}