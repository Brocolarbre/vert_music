import 'package:flutter/material.dart';
import 'package:vert_music/features/settings/domain/language.dart';
import 'package:vert_music/features/settings/presentation/settings_controller.dart';
import 'package:vert_music/features/settings/domain/theme_mode.dart';
import 'package:vert_music/core/theme/colors.dart';
import 'package:vert_music/core/theme/dimensions.dart';
import 'package:vert_music/localization/localization.g.dart';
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
                  child: Text(themeModeToNativeThemeMode(themeMode)),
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
                  child: Text(languageToNativeLanguage(language)),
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
        children: [
          Expanded(
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
          ),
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
      trailing: SizedBox(
        width: 100.0,
        child: widget
      ),
    );
  }

  String languageToNativeLanguage(Language language) {
    final t = Translations.of(context);

    return switch (language) {
      Language.system => t.system,
      Language.english => 'English',
      Language.french => 'Français',
      Language.italian => 'Italiano',
      Language.german => 'Deutsch',
      Language.spanish => 'Español',
    };
  }

  String themeModeToNativeThemeMode(ApplicationThemeMode themeMode) {
    final t = Translations.of(context);

    return switch (themeMode) {
      ApplicationThemeMode.system => t.system,
      ApplicationThemeMode.dark => t.dark,
      ApplicationThemeMode.light => t.light,
    };
  }
}