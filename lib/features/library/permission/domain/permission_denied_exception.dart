import 'package:permission_handler/permission_handler.dart';

class PermissionDeniedException implements Exception {
  final Permission permission;
  final PermissionStatus status;

  const PermissionDeniedException({
    required this.permission,
    required this.status,
  });

  bool get isPermanentlyDenied => status.isPermanentlyDenied;

  @override
  String toString() {
    return 'Permission denied: $permission ($status)';
  }
}