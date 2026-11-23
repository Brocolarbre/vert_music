import 'package:music_player/core/platform/music_directory_provider/music_directory_provider.dart';

class AndroidMusicDirectoryProvider implements MusicDirectoryProvider {
  @override
  String getMusicDirectory() {
    return '/storage/emulated/0/Music';
  }
}