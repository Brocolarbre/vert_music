import 'package:flutter/material.dart';
import 'package:music_player/core/settings/domain/settings.dart';
import 'package:music_player/core/settings/domain/settings_service.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Settings _settings;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Column(
        children: [
          ListTile(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Load batch size'),
                const SizedBox(width: 6.0),
                const Tooltip(
                  message: 'The number of tracks loaded in each batch. Batch loading occurs when scrolling or opening a folder.',
                  triggerMode: TooltipTriggerMode.tap,
                  showDuration: Duration(seconds: 30),
                  constraints: BoxConstraints(maxWidth: 300),
                  child: Icon(
                    Icons.help_outline,
                    size: 18.0,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            trailing: DropdownButton<int>(
              value: _settings.loadBatchSize,
              items: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 40, 50].map(
                (size) => DropdownMenuItem<int>(
                  value: size,
                  child: Text('$size tracks'),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _settings.loadBatchSize = value;
                  });

                  final settingsService = context.read<SettingsService>();

                  settingsService.setSettings(Settings(
                    loadBatchSize: value,
                    playlistsPageItemsPerRow: _settings.playlistsPageItemsPerRow,
                  ));
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _loadSettings() async {
    _isLoading = true;

    final settingsService = context.read<SettingsService>();
    final Settings settings = await settingsService.getSettings();

    if (!mounted) return;

    setState(() {
      _settings = settings;
      _isLoading = false;
    });
  }
}