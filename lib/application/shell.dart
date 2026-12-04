import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vert_music/application/home_page.dart';
import 'package:vert_music/features/library/library/domain/library_repository.dart';
import 'package:vert_music/features/player/presentation/overlay/player_overlay.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  static const Duration _minimumInterval = Duration(seconds: 30);

  DateTime? _lastSynchronization;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    final last = _lastSynchronization;
    if (last != null && DateTime.now().difference(last) < _minimumInterval) return;

    _lastSynchronization = DateTime.now();
    unawaited(_synchronizeLibrary());
  }

  Future<void> _synchronizeLibrary() async {
    try {
      await context.read<LibraryRepository>().synchronize();
    } catch (error, stackTrace) {
      debugPrint('Failed to synchronize the library: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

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