import 'dart:io';

import 'package:path/path.dart' as p;

class ScannedFile {
  final String path;
  final String directory;
  final int size;
  final int modifiedAt;

  const ScannedFile({
    required this.path,
    required this.directory,
    required this.size,
    required this.modifiedAt,
  });
}

class LibrarySnapshot {
  final bool rootExists;
  final List<ScannedFile> files;
  final List<String> directories;

  const LibrarySnapshot({
    required this.rootExists,
    required this.files,
    required this.directories,
  });
}

class LibraryScanner {
  static const Set<String> _audioExtensions = {'.mp3', '.wav', '.m4a', '.ogg', '.flac', '.aac', '.opus'};
  static const int _statConcurrency = 16;

  Future<LibrarySnapshot> scanLibrary(String root) async {
    final rootDirectory = Directory(root);

    if (!await rootDirectory.exists()) {
      return const LibrarySnapshot(rootExists: false, files: [], directories: []);
    }

    final files = <ScannedFile>[];
    final directories = <String>[];
    final stack = <Directory>[rootDirectory];

    while (stack.isNotEmpty) {
      final directory = stack.removeLast();
      directories.add(directory.path);

      final audioFiles = <File>[];

      try {
        await for (final entry in directory.list(recursive: false, followLinks: false)) {
          final name = p.basename(entry.path);
          if (name.startsWith('.')) continue;

          if (entry is Directory) {
            stack.add(entry);
          } else if (entry is File && _audioExtensions.contains(p.extension(name).toLowerCase())) {
            audioFiles.add(entry);
          }
        }
      } on FileSystemException {
        continue;
      }

      for (var i = 0; i < audioFiles.length; i += _statConcurrency) {
        final group = audioFiles.skip(i).take(_statConcurrency).toList();

        final results = await Future.wait(group.map((file) async {
          try {
            final stat = await file.stat();
            if (stat.type == FileSystemEntityType.notFound) return null;

            return ScannedFile(path: file.path, directory: directory.path, size: stat.size, modifiedAt: stat.modified.millisecondsSinceEpoch);
          } on FileSystemException {
            return null;
          }
        }));

        files.addAll(results.whereType<ScannedFile>());
      }
    }

    return LibrarySnapshot(rootExists: true, files: files, directories: directories);
  }
}