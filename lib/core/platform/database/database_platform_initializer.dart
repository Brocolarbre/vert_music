import 'dart:io';

abstract final class DatabasePlatformInitializer {
  static void initialize() {
    if (Platform.isAndroid) return;

    throw UnsupportedError('Unsupported platform: "${Platform.operatingSystem}"');
  }
}