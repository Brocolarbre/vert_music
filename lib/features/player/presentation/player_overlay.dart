import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:music_player/features/library/loader/domain/track.dart';
import 'package:music_player/features/player/presentation/animated_artwork.dart';
import 'package:music_player/features/player/presentation/mini_player_content.dart';
import 'package:music_player/features/player/presentation/player_overlay_controller.dart';
import 'package:music_player/features/player/presentation/full_player_content.dart';
import 'package:music_player/features/player/presentation/player_controller.dart';
import 'package:music_player/core/theme/colors.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:provider/provider.dart';

class PlayerOverlay extends StatefulWidget {
  const PlayerOverlay({super.key});

  @override
  State<PlayerOverlay> createState() => _PlayerOverlayState();
}

class _PlayerOverlayState extends State<PlayerOverlay> with SingleTickerProviderStateMixin {
  static const double miniPlayerHeight = 70.0;
  static const double fullPlayerArtworkPosition = 130.0;

  late final PlayerOverlayController _overlayController;
  late final AnimationController _animationController;

  bool _isDragging = false;

  @override
  void initState() {
    super.initState();

    _overlayController = context.read<PlayerOverlayController>();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );

    _overlayController.addListener(_onOverlayStateChanged);
  }

  @override
  void dispose() {
    _overlayController.removeListener(_onOverlayStateChanged);
    _animationController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final hasCurrentTrack = context.select<PlayerController, bool>(
      (player) => player.trackList.hasCurrentTrack,
    );

    final currentTrack = context.select<PlayerController, Track?>(
      (player) => player.currentTrack,
    );

    final previousTrack = context.select<PlayerController, Track?>(
      (player) => player.trackList.hasCurrentTrack ? player.trackList.getPreviousTrack() : null,
    );

    final nextTrack = context.select<PlayerController, Track?>(
      (player) => player.trackList.hasCurrentTrack ? player.trackList.getNextTrack() : null,
    );

    if (!hasCurrentTrack || currentTrack == null || previousTrack == null || nextTrack == null) {
      return const SizedBox.shrink();
    }
        
    return PopScope(
      canPop: !_overlayController.isExpanded,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _overlayController.isExpanded) {
          collapse();
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          return AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              final playerController = context.read<PlayerController>();

              final progress = Curves.easeInOutQuad.transform(_animationController.value);
              final height = lerpDouble(miniPlayerHeight, constraints.maxHeight, progress)!;
              final borderRadius = BorderRadius.lerp(BorderRadius.circular(ApplicationDimensions.radiusExtraLarge), BorderRadius.zero, progress)!;
              final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
              final bottomOffset = lerpDouble(bottomInset, 0.0, progress)!;

              final miniRect = Rect.fromLTWH(ApplicationDimensions.spacingMedium, constraints.maxHeight - miniPlayerHeight + (miniPlayerHeight - ApplicationDimensions.iconMedium) / 2, ApplicationDimensions.iconMedium, ApplicationDimensions.iconMedium);
              final fullRect = Rect.fromLTWH((constraints.maxWidth - FullPlayerContent.artworkSize) / 2.0, fullPlayerArtworkPosition, FullPlayerContent.artworkSize, FullPlayerContent.artworkSize);
      
              return Stack(
                children: [
                  Positioned(
                    left: 0.0,
                    right: 0.0,
                    bottom: bottomOffset,
                    height: height,
                    child: GestureDetector(
                      onTap: expand,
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
                              child: Material(
                                color: ApplicationColors.primary,
                                child: Stack(
                                  children: [
                                    _buildMiniPlayer(_animationController.value, bottomOffset),
                                    _buildFullPlayer(_animationController.value),
                                    AnimatedArtwork(
                                      progress: progress,
                                      miniRect: miniRect,
                                      fullRect: fullRect,
                                      track: currentTrack.path,
                                      previousTrack: previousTrack.path,
                                      nextTrack: nextTrack.path,
                                      onNext: playerController.nextTrack,
                                      onPrevious: playerController.previousTrack,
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
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void expand() {
    _overlayController.expand();
  }

  void collapse() {
    _overlayController.collapse();
  }

  Widget _buildMiniPlayer(double value, double bottomOffset) {
    final opacity = 1.0 - Curves.easeIn.transform(const Interval(0.15, 0.45).transform(value));

    return Positioned(
      left: 0,
      right: 0,
      bottom: MediaQuery.viewPaddingOf(context).bottom - bottomOffset,
      height: miniPlayerHeight,
      child: IgnorePointer(
        ignoring: value >= 0.45,
        child: Opacity(
          opacity: opacity,
          child: const MiniPlayerContent(),
        ),
      ),
    );
  }

  Widget _buildFullPlayer(double value) {
    final opacity = Curves.easeOut.transform(const Interval(0.45, 0.85).transform(value));

    if (value <= 0.0) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: TickerMode(
        enabled: value > 0.0,
        child: IgnorePointer(
          ignoring: value < 0.45,
          child: Opacity(
            opacity: opacity,
            child: FullPlayerContent(
              onCollapse: collapse,
            ),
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