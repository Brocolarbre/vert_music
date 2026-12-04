import 'package:vert_music/features/library/library/domain/library_changes.dart';
import 'package:vert_music/features/library/library/domain/library_directory.dart';

abstract class LibraryRepository {
  Stream<LibraryChanges> get changes;
  
  Future<LibraryChanges> synchronize();
  Future<LibraryDirectory> getDirectories(String path);
}