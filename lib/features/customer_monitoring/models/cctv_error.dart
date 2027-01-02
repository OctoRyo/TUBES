enum CctvErrorType {
  invalidConfig,
  unauthorized,
  timeout,
  networkUnreachable,
  httpError,
  invalidImage,
  unknown,
}

class CctvException implements Exception {
  final CctvErrorType type;
  final String message;
  final int? statusCode;

  const CctvException({
    required this.type,
    required this.message,
    this.statusCode,
  });

  bool get isAuthError => type == CctvErrorType.unauthorized;

  @override
  String toString() => message;
}
