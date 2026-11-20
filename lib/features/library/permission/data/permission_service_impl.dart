import 'package:music_player/features/library/permission/domain/permission_denied_exception.dart';
import 'package:music_player/features/library/permission/domain/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionServiceImpl implements PermissionService {
  final Map<Permission, Future<PermissionStatus>> _pendingRequests = {};

  @override
  Future<void> request(Permission permission) async {
    var status = await permission.status;

    if (!status.isGranted && !status.isPermanentlyDenied && !status.isRestricted) {
      status = await _requestPermission(permission);
    }

    if (!status.isGranted) {
      throw PermissionDeniedException(permission: permission, status: status);
    }
  }

  @override
  Future<bool> isGranted(Permission permission) async {
    return (await permission.status).isGranted;
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) {
    return permission.shouldShowRequestRationale;
  }

  Future<PermissionStatus> _requestPermission(Permission permission) {
    final existingRequest = _pendingRequests[permission];

    if (existingRequest != null) {
      return existingRequest;
    }

    late final Future<PermissionStatus> request;

    request = permission.request().whenComplete(() {
      if (identical(_pendingRequests[permission], request)) {
        _pendingRequests.remove(permission);
      }
    });

    _pendingRequests[permission] = request;

    return request;
  }
}