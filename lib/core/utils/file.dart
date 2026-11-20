import 'dart:io';
import 'dart:typed_data';

abstract final class FileUtils {
  static Future<String> readFileAsString(String path) async {
    File file = File(path);
    
    if(!await file.exists()) {
      return '';
    }

    return file.readAsString();
  }

  static Future<void> writeFileAsString(String path, String content) async {
    File file = File(path);

    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  static Future<Uint8List> readFileAsBytes(String path) async {
    File file = File(path);
    
    if(!await file.exists()) {
      return Uint8List(0);
    }

    return file.readAsBytes();
  }

  static Future<void> writeFileAsBytes(String path, Uint8List content) async {
    File file = File(path);

    await file.parent.create(recursive: true);
    await file.writeAsBytes(content);
  }
}