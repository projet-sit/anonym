/// Exceptions métier de l'application
class AppException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;

  AppException(this.message, {this.code, this.statusCode});

  @override
  String toString() => 'AppException: $message (code: $code, status: $statusCode)';
}

class NetworkException extends AppException {
  NetworkException(super.message, {super.code, super.statusCode});
}

class AuthException extends AppException {
  AuthException(super.message, {super.code, super.statusCode});
}

class NotFoundException extends AppException {
  NotFoundException(super.message, {super.code, super.statusCode});
}
