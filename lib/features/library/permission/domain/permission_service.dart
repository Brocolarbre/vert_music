import 'package:permission_handler/permission_handler.dart';

abstract class PermissionService {
  Future<void> request(Permission permission);
  Future<bool> isGranted(Permission permission);
  Future<bool> shouldShowRationale(Permission permission);
}