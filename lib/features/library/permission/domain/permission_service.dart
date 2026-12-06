abstract class PermissionService {
  Future<void> requestAudioAccess();
  Future<bool> hasAudioAccess();
  Future<bool> shouldShowAudioAccessRationale();
}