/// Base exception for all application exceptions
class AppException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  const AppException({
    required this.message,
    this.statusCode,
    this.code,
  });

  @override
  String toString() => 'AppException: $message (code: $code, status: $statusCode)';
}

/// Server-side exceptions
class ServerException extends AppException {
  const ServerException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Network / connectivity exceptions
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Cache / local storage exceptions
class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Authentication exceptions
class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Payment exceptions
class PaymentException extends AppException {
  const PaymentException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Validation exceptions (input, form)
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors;

  const ValidationException({
    required super.message,
    super.statusCode,
    super.code,
    this.fieldErrors,
  });
}

/// Not found exceptions
class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Unauthorized exceptions
class UnauthorizedException extends AppException {
  const UnauthorizedException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Forbidden exceptions
class ForbiddenException extends AppException {
  const ForbiddenException({
    required super.message,
    super.statusCode,
    super.code,
  });
}

/// Rate limit exceptions
class RateLimitException extends AppException {
  final Duration? retryAfter;

  const RateLimitException({
    required super.message,
    super.statusCode,
    super.code,
    this.retryAfter,
  });
}