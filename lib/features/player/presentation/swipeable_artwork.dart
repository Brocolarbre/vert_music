import 'package:flutter/material.dart';
import 'package:music_player/features/player/presentation/artwork.dart';

class SwipeableArtwork extends StatefulWidget {
  final String track;
  final String previousTrack;
  final String nextTrack;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final double borderRadius;
  final double size;
  final bool enabled;
  final double adjacentCardsOpacity;

  const SwipeableArtwork({
    super.key,
    required this.track,
    required this.previousTrack,
    required this.nextTrack,
    required this.onNext,
    required this.onPrevious,
    required this.borderRadius,
    required this.size,
    this.enabled = true,
    this.adjacentCardsOpacity = 1.0,
  });

  @override
  State<SwipeableArtwork> createState() => _SwipeableArtworkState();
}

class _SwipeableArtworkState extends State<SwipeableArtwork> with SingleTickerProviderStateMixin {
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
  void didUpdateWidget(covariant SwipeableArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track != widget.track) {
      _dragOffset = 0;
      _startOffset = 0;
      _targetOffset = 0;
      _controller.reset();
      _isAnimating = false;
    }

    if (oldWidget.enabled && !widget.enabled) {
      _dragOffset = 0;
      _startOffset = 0;
      _targetOffset = 0;
      _controller.stop();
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
    final cardSpacing = widget.size * 2.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: widget.enabled ? _handleDragStart : null,
      onHorizontalDragUpdate: widget.enabled ? _handleDragUpdate : null,
      onHorizontalDragEnd: widget.enabled ? _handleDragEnd : null,
      child: SizedBox(
        width: widget.size + cardSpacing * 2.0,
        height: widget.size,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                _buildArtwork(track: widget.previousTrack, offset: -cardSpacing + _dragOffset, opacity: widget.adjacentCardsOpacity),
                _buildArtwork(track: widget.nextTrack, offset: cardSpacing + _dragOffset, opacity: widget.adjacentCardsOpacity),
                _buildArtwork(track: widget.track, offset: _dragOffset),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildArtwork({required String track, required double offset, double opacity = 1.0}) {
    return Align(
      key: ValueKey(track),
      alignment: Alignment.center,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(offset, 0.0),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: Card(
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.borderRadius)),
              clipBehavior: Clip.antiAlias,
              child: Artwork(
                track: track,
                size: widget.size,
              ),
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

    final cardSpacing = widget.size * 2.0;

    setState(() {
      _dragOffset += details.delta.dx;
      _dragOffset = _dragOffset.clamp(-cardSpacing, cardSpacing);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0.0;
    final cardSpacing = widget.size * 2.0;
    final threshold = cardSpacing * _swipeThreshold;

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
      direction * cardSpacing,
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