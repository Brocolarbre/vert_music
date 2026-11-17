import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/swipeable_track_artwork.dart';
import 'package:music_player/shared/features/track_player/presentation/track_artwork.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';

class AnimatedTrackArtwork extends StatelessWidget {
  final double progress;
  final Rect miniRect;
  final Rect fullRect;

  final String track;
  final String previousTrack;
  final String nextTrack;

  final VoidCallback onNext;
  final VoidCallback onPrevious;

  final bool swipeEnabled;

  const AnimatedTrackArtwork({
    super.key,
    required this.progress,
    required this.miniRect,
    required this.fullRect,
    required this.track,
    required this.previousTrack,
    required this.nextTrack,
    required this.onNext,
    required this.onPrevious,
    required this.swipeEnabled,
  });

  @override
  Widget build(BuildContext context) {
    final rect = Rect.lerp(miniRect, fullRect, progress)!;
    final borderRadius = lerpDouble(ApplicationDimensions.radiusSmall, ApplicationDimensions.radiusMedium, progress)!;
    final adjacentCardsOpacity = Curves.easeInOut.transform(((progress - 0.85) / 0.15).clamp(0.0, 1.0));

    return Positioned.fromRect(
      rect: rect,
      child: Opacity(
        opacity: 1.0,
        child: SwipeableTrackArtwork(
          track: track,
          previousTrack: previousTrack,
          nextTrack: nextTrack,
          onNext: onNext,
          onPrevious: onPrevious,
          size: rect.width,
          borderRadius: borderRadius,
          enabled: swipeEnabled,
          adjacentCardsOpacity: adjacentCardsOpacity,
        ),
      ),
    );
  }
}