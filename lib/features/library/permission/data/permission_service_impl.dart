import 'package:vert_music/features/library/permission/domain/permission_denied_exception.dart';
import 'package:vert_music/features/library/permission/domain/permission_service.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionServiceImpl implements PermissionService {
  final Map<Permission, Future<PermissionStatus>> _pendingRequests = {};
  static const Permission _audioPermission = Permission.audio;

  @override
  Future<void> requestAudioAccess() async {
    var status = await _audioPermission.status;

    if (!status.isGranted && !status.isPermanentlyDenied && !status.isRestricted) {
      status = await _requestPermission(_audioPermission);
    }

    if (!status.isGranted) {
      throw PermissionDeniedException(reason: _mapDenialReason(status));
    }
  }

  @override
  Future<bool> hasAudioAccess() async {
    return (await _audioPermission.status).isGranted;
  }

  @override
  Future<bool> shouldShowAudioAccessRationale() {
    return _audioPermission.shouldShowRequestRationale;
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

  PermissionDenialReason _mapDenialReason(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.permanentlyDenied: return PermissionDenialReason.permanentlyDenied;
      case PermissionStatus.restricted: return PermissionDenialReason.restricted;
      default: return PermissionDenialReason.denied;
    }
  }
}