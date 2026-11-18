import 'package:flutter/material.dart';
import 'package:music_player/theme/tokens/application_dimensions.dart';
import 'package:music_player/utils/permission/permission_denied_exception.dart';
import 'package:music_player/utils/permission/permission_utils.dart';

class PermissionDeniedView extends StatelessWidget {
  final String title;
  final String description;
  final String permanentlyDeniedDescription;
  final PermissionDeniedException error;
  final VoidCallback onRetry;

  const PermissionDeniedView({
    super.key,
    required this.title,
    required this.description,
    required this.permanentlyDeniedDescription,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final permanentlyDenied = error.isPermanentlyDenied;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ApplicationDimensions.spacingLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.music_off,
              size: ApplicationDimensions.iconLarge,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: ApplicationDimensions.spacingMedium),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ApplicationDimensions.spacingSmall),
            Text(
              permanentlyDenied ? permanentlyDeniedDescription : description,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ApplicationDimensions.spacingLarge),
            if (permanentlyDenied) ...[
              FilledButton.icon(
                onPressed: () async {
                  await PermissionUtils.openSettings();
                },
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Open settings'),
              ),
              const SizedBox(height: ApplicationDimensions.spacingSmall),
              TextButton(
                onPressed: onRetry,
                child: const Text('I have enabled access'),
              ),
            ] else
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
          ],
        ),
      ),
    );
  }
}