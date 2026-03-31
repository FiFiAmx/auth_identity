class AuthException implements Exception {
  const AuthException({required this.code, required this.message, this.cause});

  final String code;
  final String message;
  final Object? cause;

  @override
  String toString() {
    return 'AuthException(code: $code, message: $message, cause: $cause)';
  }
}
