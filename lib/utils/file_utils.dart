import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

class FileUtils {
  static Future<String> readFileString(String path) async {
    Directory directory = await getApplicationDocumentsDirectory();
    File file = File('${directory.path}/$path');
    
    if(!await file.exists()) {
      return '';
    }

    return file.readAsString();
  }

  static Future<bool> writeFileString(String path, String content) async {
    try {
      Directory directory = await getApplicationDocumentsDirectory();
      File file = File('${directory.path}/$path');
      await file.parent.create(recursive: true);
      await file.writeAsString(content);
      return true;
    } catch (error) {
      return false;
    }
  }

  static Future<Uint8List> readFileBytes(String path) async {
    Directory directory = await getApplicationDocumentsDirectory();
    File file = File('${directory.path}/$path');
    
    if(!await file.exists()) {
      return Uint8List(0);
    }

    return file.readAsBytes();
  }

  static Future<bool> writeFileBytes(String path, Uint8List content) async {
    try {
      Directory directory = await getApplicationDocumentsDirectory();
      File file = File('${directory.path}/$path');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(content);
      return true;
    } catch (error) {
      return false;
    }
  }
}