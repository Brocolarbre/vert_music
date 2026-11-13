import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:music_player/shared/features/track_player/presentation/mini_player.dart';
import 'package:music_player/shared/features/track_player/presentation/player_overlay_controller.dart';
import 'package:music_player/shared/features/track_player/presentation/track_player.dart';
import 'package:provider/provider.dart';

class PlayerOverlay extends StatefulWidget {
  const PlayerOverlay({super.key});

  @override
  State<PlayerOverlay> createState() => _PlayerOverlayState();
}

class _PlayerOverlayState extends State<PlayerOverlay> with SingleTickerProviderStateMixin {
  static const double miniPlayerHeight = 120;

  late final PlayerOverlayController _overlayController;
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _overlayController = context.read<PlayerOverlayController>();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
      value: _overlayController.isExpanded ? 1.0 : 0.0,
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
    return PopScope(
      canPop: !_overlayController.isExpanded,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _overlayController.isExpanded) {
          collapse();
        }
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.bottomCenter,
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                final progress = Curves.easeInOutCubic.transform(_animationController.value);
                final height = lerpDouble(miniPlayerHeight, constraints.maxHeight, progress)!;
      
                return SizedBox(
                  width: double.infinity,
                  height: height,
                  child: ClipRect(
                    child: OverflowBox(
                      alignment: Alignment.bottomCenter,
                      minHeight: constraints.maxHeight,
                      maxHeight: constraints.maxHeight,
                      child: SizedBox(
                        width: double.infinity,
                        height: constraints.maxHeight,
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: IgnorePointer(
                                ignoring: progress >= 1.0,
                                child: Opacity(
                                  opacity: 1.0 - progress,
                                  child: MiniPlayer(onExpand: expand),
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: IgnorePointer(
                                ignoring: progress <= 0.0,
                                child: Opacity(
                                  opacity: progress,
                                  child: TrackPlayer(onCollapse: collapse),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }
      ),
    );
  }

  void expand() {
    _overlayController.expand();
  }

  void collapse() {
    _overlayController.collapse();
  }

  void _onOverlayStateChanged() {
    if (_overlayController.isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }
}