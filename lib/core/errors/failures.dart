/// Base class for all failure and error scenarios in the domain/data layer.
abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  String toString() => '$runtimeType: $message${code != null ? ' (Code: $code)' : ''}';
}

/// Failure representing server or database errors (e.g., Supabase PostgREST error).
class ServerFailure extends Failure {
  final int? statusCode;

  const ServerFailure(super.message, {super.code, this.statusCode});
}

/// Failure representing authentication / authorization errors.
class AuthFailure extends Failure {
  const AuthFailure(super.message, {super.code});
}

/// Failure representing network connectivity or timeout issues.
class NetworkFailure extends Failure {
  const NetworkFailure(super.message, {super.code});
}

/// Failure representing user input validation errors.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

/// Failure representing resource not found.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message, {super.code});
}

/// Failure representing platform channel or hardware/device errors (e.g., ImagePicker, Camera).
class PlatformFailure extends Failure {
  const PlatformFailure(super.message, {super.code});
}

/// Failure for unhandled or unknown errors.
class UnknownFailure extends Failure {
  const UnknownFailure(super.message, {super.code});
}
