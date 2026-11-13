import 'package:flutter/material.dart';
import 'package:music_player/application/home_page.dart';
import 'package:music_player/shared/features/track_player/presentation/player_overlay.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
            Navigator(
            onGenerateRoute: (_) {
              return MaterialPageRoute(
                builder: (_) => const HomePage(),
              );
            },
          ),
          const PlayerOverlay(),
        ],
      ),
    );
  }
}