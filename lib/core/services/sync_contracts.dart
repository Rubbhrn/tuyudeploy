class RemoteStudentIdentity {
  const RemoteStudentIdentity({
    required this.studentId,
    required this.authUserId,
  });

  final String studentId;
  final String authUserId;
}

abstract interface class SyncIdentityProvider {
  Future<String> requireAnonymousUserId();
}

abstract interface class SyncRemoteGateway {
  Future<RemoteStudentIdentity?> resolveOwnStudent(String authUserId);

  Future<void> insertEmotionEventIfAbsent(Map<String, Object?> event);

  Future<void> insertGameEventIfAbsent(Map<String, Object?> event);
}

class SyncFailure implements Exception {
  const SyncFailure(this.code);

  final String code;

  @override
  String toString() => code;
}
