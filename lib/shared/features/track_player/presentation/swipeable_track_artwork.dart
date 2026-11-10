import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/track_artwork.dart';

class SwipeableTrackArtwork extends StatefulWidget {
  final String track;
  final String previousTrack;
  final String nextTrack;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const SwipeableTrackArtwork({
    super.key,
    required this.track,
    required this.previousTrack,
    required this.nextTrack,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  State<SwipeableTrackArtwork> createState() => _SwipeableTrackArtworkState();
}

class _SwipeableTrackArtworkState extends State<SwipeableTrackArtwork> {
  int _direction = -1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: _handleSwipe,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) {
          final isIncoming = animation.status != AnimationStatus.reverse;
          final beginOffset = isIncoming ? Offset(-_direction.toDouble(), 0) : Offset(_direction.toDouble(), 0);

          final slideAnimation = Tween<Offset>(
            begin: beginOffset,
            end: Offset.zero,
          ).animate(animation);

          return SlideTransition(
            position: slideAnimation,
            child: child,
          );
        },
        child: Card(
          key: ValueKey(widget.track),
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: TrackArtwork(
              track: widget.track,
              size: 200.0,
            ),
          ),
        ),
      ),
    );
  }

  void _handleSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;

    if (velocity < -200) {
      setState(() => _direction = -1);
      widget.onPrevious();
    } else if (velocity > 200) {
      setState(() => _direction = 1);
      widget.onNext();
    }
  }
}