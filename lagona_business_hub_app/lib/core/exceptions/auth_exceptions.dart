class AuthCredentialException implements Exception {
  final String message;

  const AuthCredentialException(this.message);

  @override
  String toString() => 'AuthCredentialException: $message';
}

class AuthStatusException implements Exception {
  final String message;
  final String userId;
  final String userStatus;

  const AuthStatusException(this.message, this.userId, this.userStatus);

  @override
  String toString() =>
      'AuthStatusException: $message (User: $userId, Status: $userStatus)';
}
