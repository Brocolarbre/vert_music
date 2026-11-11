import 'package:flutter/material.dart';
import 'package:music_player/core/settings/application/settings_service_controller.dart';
import 'package:music_player/theme/tokens/application_colors.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsServiceController>().settings;
    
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
                const SizedBox(width: ApplicationDimensions.spacingSmall),
                Tooltip(
                  message: 'The number of tracks loaded in each batch. Batch loading occurs when scrolling or opening a folder.',
                  triggerMode: TooltipTriggerMode.tap,
                  showDuration: Duration(seconds: 30),
                  constraints: BoxConstraints(maxWidth: 300),
                  child: Icon(
                    Icons.help_outline,
                    size: ApplicationDimensions.iconSmall,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: ApplicationColors.opacityMedium),
                  ),
                ),
              ],
            ),
            trailing: DropdownButton<int>(
              value: settings.loadBatchSize,
              items: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 40, 50].map(
                (size) => DropdownMenuItem<int>(
                  value: size,
                  child: Text('$size tracks'),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsServiceController>().setLoadBatchSize(value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}