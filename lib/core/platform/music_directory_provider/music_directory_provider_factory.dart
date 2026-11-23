import 'dart:io';

import 'package:music_player/core/platform/music_directory_provider/android/android_music_directory_provider.dart';
import 'package:music_player/core/platform/music_directory_provider/music_directory_provider.dart';

abstract final class MusicDirectoryProviderFactory {
  static MusicDirectoryProvider create() {
    if (Platform.isAndroid) return AndroidMusicDirectoryProvider();

    throw UnsupportedError('Unsupported platform: "${Platform.operatingSystem}"');
  }
}