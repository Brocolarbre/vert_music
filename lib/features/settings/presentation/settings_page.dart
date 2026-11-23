import 'package:flutter/material.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';
import 'package:music_player/core/theme/colors.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>().settings;
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Column(
        children: [
          _buildSettingsListTile(
            widget: DropdownButton<ApplicationThemeMode>(
              value: settings.themeMode,
              items: ApplicationThemeMode.values.map(
                (themeMode) => DropdownMenuItem<ApplicationThemeMode>(
                  value: themeMode,
                  child: Text(themeMode.name[0].toUpperCase() + themeMode.name.substring(1)),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsController>().setThemeMode(value);
                }
              },
            ),
            title: 'Theme',
          ),
          _buildSettingsListTile(
            widget: DropdownButton<int>(
              value: settings.loadBatchSize,
              items: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 15, 20, 25, 30, 40, 50].map(
                (size) => DropdownMenuItem<int>(
                  value: size,
                  child: Text('$size tracks'),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsController>().setLoadBatchSize(value);
                }
              },
            ),
            title: 'Load batch size',
            tooltip: 'The number of tracks loaded in each batch. Batch loading occurs when scrolling or opening a folder.',
          ),
          _buildSettingsListTile(
            widget: DropdownButton<int>(
              value: settings.maximimArtworkSize,
              items: [32, 64, 128, 256, 512, 1024].map(
                (size) => DropdownMenuItem<int>(
                  value: size,
                  child: Text('${size}px'),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsController>().setMaximumArtworkSize(value);
                }
              },
            ),
            title: 'Maximum artwork size',
            tooltip: 'The maximum number of pixels on the longer axis of the artwork.',
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsListTile({required Widget widget, required String title, String? tooltip}) {
    return ListTile(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title),
          const SizedBox(width: ApplicationDimensions.spacingSmall),
          if (tooltip != null)
            Tooltip(
              message: tooltip,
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
      trailing: widget,
    );
  }
}