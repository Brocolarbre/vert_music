import 'package:flutter/material.dart';
import 'package:music_player/application/home_page.dart';
import 'package:music_player/features/player/presentation/overlay/player_overlay.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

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