import 'failures.dart';

/// Low-level exceptions thrown by the data layer (network/storage).
/// These are caught by repositories and mapped to [Failure]s via [toFailure].
abstract class AppException implements Exception {
  const AppException(this.message);
  final String message;

  Failure toFailure();

  @override
  String toString() => '$runtimeType: $message';
}

class ServerException extends AppException {
  ServerException(super.message, {this.statusCode});
  final int? statusCode;

  @override
  Failure toFailure() => ServerFailure(message, statusCode: statusCode);
}

class NetworkException extends AppException {
  NetworkException([super.message = 'No internet connection']);

  @override
  Failure toFailure() => NetworkFailure(message);
}

class UnauthorizedException extends AppException {
  UnauthorizedException([super.message = 'Unauthorized']);

  @override
  Failure toFailure() => UnauthorizedFailure(message);
}

class CacheException extends AppException {
  CacheException([super.message = 'Cache error']);

  @override
  Failure toFailure() => UnknownFailure(message);
}
