import 'package:music_player/features/library/library/domain/library_directory.dart';

abstract class LibraryRepository {
  Future<LibraryDirectory> getDirectories(String path);
}