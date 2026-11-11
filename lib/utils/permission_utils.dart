import 'package:permission_handler/permission_handler.dart';

abstract final class PermissionUtils {
  static Future<bool> requestPermission(Permission permission) async {
    PermissionStatus status = await permission.request();
    return status.isGranted;
  }
}