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

class _SwipeableTrackArtworkState extends State<SwipeableTrackArtwork> with SingleTickerProviderStateMixin {
  static const double _cardSize = 200.0;
  static const double _cardSpacing = 400.0;
  static const double _swipeThreshold = 0.5;

  late final AnimationController _controller;

  double _dragOffset = 0.0;
  double _startOffset = 0.0;
  double _targetOffset = 0.0;

  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(() {
      final t = Curves.easeOutCubic.transform(_controller.value);

      setState(() {
        _dragOffset = _startOffset + (_targetOffset - _startOffset) * t;
      });
    });
  }

  @override
  void didUpdateWidget(covariant SwipeableTrackArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track != widget.track) {
      _dragOffset = 0;
      _startOffset = 0;
      _targetOffset = 0;
      _controller.reset();
      _isAnimating = false;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: _handleDragStart,
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: SizedBox(
        width: _cardSize + _cardSpacing * 2.0,
        height: _cardSize,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            _buildArtwork(track: widget.previousTrack, offset: -_cardSpacing + _dragOffset),
            _buildArtwork(track: widget.nextTrack, offset: _cardSpacing + _dragOffset),
            _buildArtwork(track: widget.track, offset: _dragOffset),
          ],
        ),
      ),
    );
  }

  Widget _buildArtwork({required String track, required double offset}) {
    return Align(
      key: ValueKey(track),
      alignment: Alignment.center,
      child: Transform.translate(
        offset: Offset(offset, 0),
        child: SizedBox(
          width: _cardSize,
          height: _cardSize,
          child: Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: TrackArtwork(
              track: track,
              size: _cardSize,
            ),
          ),
        ),
      ),
    );
  }

  void _handleDragStart(DragStartDetails details) {
    _controller.stop();

    _isAnimating = false;
    _startOffset = _dragOffset;
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (_isAnimating) return;

    setState(() {
      _dragOffset += details.delta.dx;
      _dragOffset = _dragOffset.clamp(-_cardSpacing, _cardSpacing);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    final threshold = _cardSpacing * _swipeThreshold;

    int direction = 0;

    if (_dragOffset < -threshold || velocity < -500) {
      direction = -1;
    } else if (_dragOffset > threshold || velocity > 500) {
      direction = 1;
    }

    if (direction == 0) {
      _animateTo(0);
      return;
    }

    _animateTo(
      direction * _cardSpacing,
      onCompleted: () {
        if (direction < 0) {
          widget.onNext();
        } else {
          widget.onPrevious();
        }
      },
    );
  }

  void _animateTo(double target, {VoidCallback? onCompleted}) {
    _controller.stop();

    _startOffset = _dragOffset;
    _targetOffset = target;

    _isAnimating = true;

    _controller.reset();

    _controller.forward().whenComplete(() {
      if (!mounted) return;

      _isAnimating = false;
      onCompleted?.call();
    });
  }
}