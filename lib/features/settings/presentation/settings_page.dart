import 'package:flutter/material.dart';
import 'package:music_player/features/settings/domain/language.dart';
import 'package:music_player/features/settings/presentation/settings_controller.dart';
import 'package:music_player/features/settings/domain/theme_mode.dart';
import 'package:music_player/core/theme/colors.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/localization/localization.g.dart';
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
    final t = Translations.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: Text(t.settings),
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
            title: t.theme,
          ),
          _buildSettingsListTile(
            widget: DropdownButton<Language>(
              value: settings.language,
              items: Language.values.map(
                (language) => DropdownMenuItem<Language>(
                  value: language,
                  child: Text(language.name[0].toUpperCase() + language.name.substring(1)),
                ),
              ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsController>().setLanguage(value);
                }
              },
            ),
            title: t.language,
          ),
          _buildSettingsListTile(
            widget: DropdownButton<int>(
              value: settings.loadBatchSize,
              items: [1, 2, 4, 8, 16, 32, 64].map(
                (size) => DropdownMenuItem<int>(
                  value: size,
                  child: Text(t.trackCount(n: size)),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsController>().setLoadBatchSize(value);
                }
              },
            ),
            title: t.loadBatchSize,
            tooltip: t.loadBatchSizeTooltip,
          ),
          _buildSettingsListTile(
            widget: DropdownButton<int>(
              value: settings.maximimArtworkSize,
              items: [32, 64, 128, 256, 512, 1024].map(
                (size) => DropdownMenuItem<int>(
                  value: size,
                  child: Text(t.artworkSize(size: size)),
                  )
                ).toList(),
              onChanged: (value) {
                if (value != null) {
                  context.read<SettingsController>().setMaximumArtworkSize(value);
                }
              },
            ),
            title: t.maximumArtworkSize,
            tooltip: t.maximumArtworkSizeTooltip,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsListTile({required Widget widget, required String title, String? tooltip}) {
    return ListTile(
      title: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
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