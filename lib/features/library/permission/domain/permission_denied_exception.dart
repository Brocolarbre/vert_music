enum PermissionDenialReason {
  denied,
  permanentlyDenied,
  restricted,
}

class PermissionDeniedException implements Exception {
  final PermissionDenialReason reason;

  const PermissionDeniedException({required this.reason});

  bool get isPermanentlyDenied => reason == PermissionDenialReason.permanentlyDenied;

  @override
  String toString() {
    return 'Permission denied: $reason';
  }
}