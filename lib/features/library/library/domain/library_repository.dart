import 'package:music_player/features/library/library/domain/library_directory.dart';

abstract class LibraryRepository {
  Future<Set<String>> getTracks(String path);
  Future<LibraryDirectory> getDirectories(String path);
}