import 'package:flutter/material.dart';
import 'package:vert_music/features/player/presentation/artwork/artwork.dart';

class SwipeableArtwork extends StatefulWidget {
  final String track;
  final String previousTrack;
  final String nextTrack;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final double borderRadius;
  final double size;
  final double? decodeSize;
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
    this.decodeSize,
    this.enabled = true,
    this.adjacentCardsOpacity = 1.0,
  });

  @override
  State<SwipeableArtwork> createState() => _SwipeableArtworkState();
}

class _SwipeableArtworkState extends State<SwipeableArtwork> with SingleTickerProviderStateMixin {
  static const double _swipeThreshold = 0.5;
  static const Duration _swipeDuration = Duration(milliseconds: 350);
  static const Duration _trackChangeTimeout = Duration(milliseconds: 200);

  late final AnimationController _controller;
  late final Animation<double> _offsetAnimation;

  double _dragOffset = 0.0;
  double _startOffset = 0.0;
  double _targetOffset = 0.0;

  bool _isAnimating = false;
  int _swipeId = 0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: _swipeDuration,
    );
    
    _offsetAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic
    );
  }

  @override
  void didUpdateWidget(covariant SwipeableArtwork oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.track != widget.track) {
      _dragOffset = 0.0;
      _startOffset = 0.0;
      _targetOffset = 0.0;
      _controller.reset();
      _isAnimating = false;
    }

    if (oldWidget.enabled && !widget.enabled) {
      _dragOffset = 0.0;
      _startOffset = 0.0;
      _targetOffset = 0.0;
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
    final usedKeys = <String>{};
    final currentTrackKey = _uniqueKey(widget.track, usedKeys);
    final previousTrackKey = _uniqueKey(widget.previousTrack, usedKeys);
    final nextTrackKey = _uniqueKey(widget.nextTrack, usedKeys);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: widget.enabled ? _handleDragStart : null,
      onHorizontalDragUpdate: widget.enabled ? _handleDragUpdate : null,
      onHorizontalDragEnd: widget.enabled ? _handleDragEnd : null,
      child: SizedBox(
        width: widget.size + cardSpacing * 2.0,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _offsetAnimation,
          builder: (context, child) {
            final animatedOffset = _isAnimating ? _startOffset + (_targetOffset - _startOffset) * _offsetAnimation.value : _dragOffset;

            return Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    if (widget.adjacentCardsOpacity > 0.0) ...[
                      _buildArtwork(key: previousTrackKey, track: widget.previousTrack, offset: -cardSpacing + animatedOffset, opacity: widget.adjacentCardsOpacity),
                      _buildArtwork(key: nextTrackKey, track: widget.nextTrack, offset: cardSpacing + animatedOffset, opacity: widget.adjacentCardsOpacity),
                    ],
                    _buildArtwork(key: currentTrackKey, track: widget.track, offset: animatedOffset),
                  ],
                ),
              ],
            );
          }
        ),
      ),
    );
  }

  Widget _buildArtwork({required Key key, required String track, required double offset, double opacity = 1.0}) {
    return Transform.translate(
      key: key,
      offset: Offset(offset, 0.0),
      child: RepaintBoundary(
        child: Opacity(
          opacity: opacity,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: ClipRRect(
              //margin: EdgeInsets.zero,
              //shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(widget.borderRadius)),
              //clipBehavior: Clip.antiAlias,
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: Artwork(
                track: track,
                size: widget.size,
                decodeSize: widget.decodeSize,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleDragStart(DragStartDetails details) {
    _swipeId++;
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
      _animateTo(0.0);
      return;
    }

    _animateTo(
      direction * cardSpacing,
      onCompleted: () => _commitSwipe(direction),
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

      _dragOffset = _targetOffset;
      _isAnimating = false;

      onCompleted?.call();
    });
  }

  Future<void> _commitSwipe(int direction) async {
    final swipeId = ++_swipeId;
    final trackBeforeSwipe = widget.track;

    if (direction < 0) {
      widget.onNext();
    } else {
      widget.onPrevious();
    }

    await Future<void>.delayed(_trackChangeTimeout);

    if (!mounted || swipeId != _swipeId || widget.track != trackBeforeSwipe) return;

    final centeredTrack = direction < 0 ? widget.nextTrack : widget.previousTrack;

    if (centeredTrack == widget.track) {
      setState(() {
        _dragOffset = 0.0;
        _startOffset = 0.0;
        _targetOffset = 0.0;
        _isAnimating = false;
      });
    } else {
      _animateTo(0.0);
    }
  }

  Key _uniqueKey(String track, Set<String> usedKeys) {
    var id = track;
    var suffix = 1;

    while (!usedKeys.add(id)) {
      id = '$track#${suffix++}';
    }

    return ValueKey(id);
  }
}