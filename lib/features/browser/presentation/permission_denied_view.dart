import 'package:flutter/material.dart';
import 'package:music_player/core/theme/dimensions.dart';
import 'package:music_player/features/library/permission/domain/permission_denied_exception.dart';
import 'package:music_player/localization/localization.g.dart';
import 'package:permission_handler/permission_handler.dart';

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
                  await openAppSettings();
                },
                icon: const Icon(Icons.settings_outlined),
                label: Text(t.openSettings),
              ),
              const SizedBox(height: ApplicationDimensions.spacingSmall),
              TextButton(
                onPressed: onRetry,
                child: Text(t.userEnabledAccess),
              ),
            ] else
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(t.retry),
              ),
          ],
        ),
      ),
    );
  }
}