import 'dart:io';

import 'package:vert_music/core/platform/music_directory_provider/android/android_music_directory_provider.dart';
import 'package:vert_music/core/platform/music_directory_provider/music_directory_provider.dart';

abstract final class MusicDirectoryProviderFactory {
  static MusicDirectoryProvider create() {
    if (Platform.isAndroid) return AndroidMusicDirectoryProvider();

    throw UnsupportedError('Unsupported platform: "${Platform.operatingSystem}"');
  }
}