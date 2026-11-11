import 'package:flutter/material.dart';
import 'package:music_player/application/home_page.dart';
import 'package:music_player/shared/features/track_player/presentation/mini_player.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Navigator(
        onGenerateRoute: (settings) {
          return MaterialPageRoute(
            builder: (_) => const HomePage(),
          );
        },
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}