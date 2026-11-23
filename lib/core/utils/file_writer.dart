import 'dart:io';
import 'dart:typed_data';

abstract final class FileWriter {
  static final Map<String, Future<void>> _writeQueues = {};
  static int _temporaryFileId = 0;

  static Future<void> writeAsString(String path, String content) async {
    await _enqueueWrite(path, () async {
      await _writeAtomically(path, (temporaryFile) {
        return temporaryFile.writeAsString(content, flush: true);
      });
    });
  }

  static Future<void> writeAsBytes(String path, Uint8List content) async {
    await _enqueueWrite(path, () async {
      await _writeAtomically(path, (temporaryFile) {
        return temporaryFile.writeAsBytes(content, flush: true);
      });
    });
  }

  static Future<void> _enqueueWrite(String path, Future<void> Function() action) {
    final key = File(path).absolute.path;

    final previous = _writeQueues[key] ?? Future<void>.value();
    final operation = previous.catchError((Object error) {}).then((_) => action());

    _writeQueues[key] = operation;

    return operation.whenComplete(() {
      if (identical(_writeQueues[key], operation)) {
        _writeQueues.remove(key);
      }
    });
  }

  static Future<void> _writeAtomically(String path, Future<void> Function(File temporaryFile) write) async {
    final file = File(path);

    await file.parent.create(recursive: true);
    final temporaryFile = File('${file.path}.${++_temporaryFileId}.tmp');

    try {
      await write(temporaryFile);
      await temporaryFile.rename(file.path);
    } finally {
      if (await temporaryFile.exists()) {
        await temporaryFile.delete();
      }
    }
  }
}