import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:vert_music/features/player/presentation/artwork/swipeable_artwork.dart';
import 'package:vert_music/core/theme/dimensions.dart';

class AnimatedArtwork extends StatelessWidget {
  final double progress;
  final Rect miniRect;
  final Rect fullRect;

  final String track;
  final String previousTrack;
  final String nextTrack;

  final VoidCallback onNext;
  final VoidCallback onPrevious;

  final bool swipeEnabled;

  const AnimatedArtwork({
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
    final scale = lerpDouble(miniRect.width / fullRect.width, 1.0, progress);
    final offset = Offset((miniRect.center.dx - fullRect.center.dx) * (1.0 - progress), (miniRect.center.dy - fullRect.center.dy) * (1.0 - progress));

    final borderRadius = lerpDouble(ApplicationDimensions.radiusExtraLarge, ApplicationDimensions.radiusMedium, progress)!;
    final adjacentCardsOpacity = Curves.easeInOut.transform(((progress - 0.85) / 0.15).clamp(0.0, 1.0));

    return Positioned.fromRect(
      rect: fullRect,
      child: IgnorePointer(
        ignoring: !swipeEnabled,
        child: Transform.translate(
          offset: offset,
          child: Transform.scale(
            scale: scale,
            child: SwipeableArtwork(
              track: track,
              previousTrack: previousTrack,
              nextTrack: nextTrack,
              onNext: onNext,
              onPrevious: onPrevious,
              size: fullRect.width,
              decodeSize: fullRect.width,
              borderRadius: borderRadius,
              enabled: swipeEnabled,
              adjacentCardsOpacity: adjacentCardsOpacity,
            ),
          ),
        ),
      ),
    );
  }
}