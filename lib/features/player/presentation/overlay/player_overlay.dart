import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:vert_music/features/library/loader/domain/track.dart';
import 'package:vert_music/features/player/presentation/artwork/animated_artwork.dart';
import 'package:vert_music/features/player/presentation/mini_player_content.dart';
import 'package:vert_music/features/player/presentation/controllers/player_overlay_controller.dart';
import 'package:vert_music/features/player/presentation/full_player_content.dart';
import 'package:vert_music/features/player/presentation/controllers/player_controller.dart';
import 'package:vert_music/core/theme/colors.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:provider/provider.dart';

class PlayerOverlay extends StatefulWidget {
  const PlayerOverlay({super.key});

  @override
  State<PlayerOverlay> createState() => _PlayerOverlayState();
}

class _PlayerOverlayState extends State<PlayerOverlay> with SingleTickerProviderStateMixin {
  static const double fullPlayerArtworkPosition = 130.0;

  late final PlayerOverlayController _overlayController;
  late final AnimationController _animationController;

  late final Animation<double> _progress;
  late final Animation<double> _miniOpacity;
  late final Animation<double> _fullOpacity;
  late final Animation<double> _borderRadius;

  bool _isDragging = false;

  @override
  void initState() {
    super.initState();

    _overlayController = context.read<PlayerOverlayController>();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _progress = CurvedAnimation(parent: _animationController, curve: Curves.easeInOutCubic);
    _miniOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.15, 0.45, curve: Curves.easeIn)));
    _fullOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _animationController, curve: const Interval(0.45, 0.85, curve: Curves.easeOut)));
    _borderRadius = Tween<double>(begin: ApplicationDimensions.radiusExtraLarge, end: 0.0).animate(_progress);

    _overlayController.addListener(_onOverlayStateChanged);

    final playerController = context.read<PlayerController>();

    playerController.addListener(_onPlayerStateChanged);

    _onPlayerStateChanged();
  }

  @override
  void dispose() {
    context.read<PlayerController>().removeListener(_onPlayerStateChanged);
    _overlayController.removeListener(_onOverlayStateChanged);
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final isVisible = context.select<PlayerOverlayController, bool>(
      (controller) => controller.isVisible,
    );

    if (!isVisible) {
      return const SizedBox.shrink();
    }

    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );

    final currentTrackPath = context.select<PlayerController, String?>(
      (player) => player.currentTrackPath,
    );
    
    final previousTrackPath = context.select<PlayerController, String?>(
      (player) => player.previousTrackPath,
    );

    final nextTrackPath = context.select<PlayerController, String?>(
      (player) => player.nextTrackPath,
    );

    if (currentTrack == null || currentTrackPath == null || previousTrackPath == null || nextTrackPath == null) {
      return const SizedBox.shrink();
    }

    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
        
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final screenHeight = constraints.maxHeight;

        final miniRect = Rect.fromLTWH(ApplicationDimensions.spacingMedium, screenHeight - ApplicationDimensions.miniPlayerOverlayHeight + (ApplicationDimensions.miniPlayerOverlayHeight - ApplicationDimensions.iconMedium) / 2, ApplicationDimensions.iconMedium, ApplicationDimensions.iconMedium);
        final fullRect = Rect.fromLTWH((screenWidth - FullPlayerContent.artworkSize) / 2.0, fullPlayerArtworkPosition, FullPlayerContent.artworkSize, FullPlayerContent.artworkSize);

        return AnimatedBuilder(
          animation: _animationController,
          child: Material(
            color: ApplicationColors.primary,
            child: Stack(
              children: [
                _buildFullPlayer(),
                _buildMiniPlayer(),
              ],
            ),
          ),
          builder: (context, child) {
            final playerController = context.read<PlayerController>();
    
            final borderRadius = BorderRadius.circular(_borderRadius.value);
            final progress = _progress.value;
            final height = lerpDouble(ApplicationDimensions.miniPlayerOverlayHeight, screenHeight, progress)!;
            final bottomOffset = lerpDouble(bottomInset, 0.0, progress)!;

            return Stack(
              children: [
                Positioned(
                  left: 0.0,
                  right: 0.0,
                  bottom: bottomOffset,
                  height: height,
                  child: GestureDetector(
                    onVerticalDragUpdate: _onDragUpdate,
                    onVerticalDragEnd: _onDragEnd,
                    child: SizedBox(
                      width: double.infinity,
                      height: height,
                      child: ClipRRect(
                        borderRadius: borderRadius,
                        child: OverflowBox(
                          alignment: Alignment.bottomCenter,
                          minHeight: constraints.maxHeight,
                          maxHeight: constraints.maxHeight,
                          child: SizedBox(
                            width: double.infinity,
                            height: constraints.maxHeight,
                            child: Stack(
                              children: [
                                Transform.translate(
                                  offset: Offset(0.0, bottomOffset),
                                  child: child!,
                                ),
                                AnimatedArtwork(
                                  progress: progress,
                                  miniRect: miniRect,
                                  fullRect: fullRect,
                                  track: currentTrackPath,
                                  previousTrack: previousTrackPath,
                                  nextTrack: nextTrackPath,
                                  onNext: playerController.playNextTrack,
                                  onPrevious: playerController.skipToPreviousTrack,
                                  swipeEnabled: _animationController.isCompleted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void expand() {
    _overlayController.expand();
  }

  void collapse() {
    _overlayController.collapse();
  }

  Widget _buildMiniPlayer() {
    return Positioned(
      left: 0.0,
      right: 0.0,
      bottom: MediaQuery.viewPaddingOf(context).bottom,
      height: ApplicationDimensions.miniPlayerOverlayHeight,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return IgnorePointer(
            ignoring: _animationController.value >= 0.45,
            child: FadeTransition(
              opacity: _miniOpacity,
              child: child,
            ),
          );
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: expand,
          child: const MiniPlayerContent(),
        ),
      ),
    );
  }

  Widget _buildFullPlayer() {
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _animationController,
        builder: ((context, child) {
          final isVisible = _animationController.value >= 0.45;

          return IgnorePointer(
            ignoring: !isVisible,
            child: TickerMode(
              enabled: isVisible,
              child: child!,
            ),
          );
        }),
        child: FadeTransition(
          opacity: _fullOpacity,
          child: FullPlayerContent(
            onCollapse: collapse,
          ),
        ),
      ),
    );
  }

  void _onOverlayStateChanged() {
    if (_isDragging) return;

    if (_overlayController.isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _onPlayerStateChanged() {
    final hasTrack = context.read<PlayerController>().currentTrack != null;

    if (hasTrack) {
      _overlayController.show();
    } else {
      _overlayController.hide();
    }
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_isDragging) {
      _isDragging = true;
      _animationController.stop();
    }

    final screenHeight = MediaQuery.of(context).size.height;
    final dragDistance = screenHeight * 0.75;
    final delta = -details.delta.dy / dragDistance;

    _animationController.value = (_animationController.value + delta).clamp(0.0, 1.0);
  }

  void _onDragEnd(DragEndDetails details) {
    _isDragging = false;

    final velocity = details.velocity.pixelsPerSecond.dy;
    final shouldExpand = velocity < -300 || (velocity.abs() <= 300 && _animationController.value >= 0.5);

    if (shouldExpand) {
      _animationController.forward();
      _overlayController.expand();
    } else {
      _animationController.reverse();
      _overlayController.collapse();
    }
  }
}