import 'dart:io';
import 'dart:typed_data';

abstract final class FileReader {
  static Future<String> readAsString(String path) async {
    File file = File(path);
    
    if(!await file.exists()) {
      return '';
    }

    return file.readAsString();
  }

  static Future<Uint8List> readAsBytes(String path) async {
    File file = File(path);
    
    if(!await file.exists()) {
      return Uint8List(0);
    }

    return file.readAsBytes();
  }
}