import 'package:vert_music/features/library/library/domain/library_directory.dart';

abstract class LibraryRepository {
  Future<LibraryDirectory> getDirectories(String path);
}