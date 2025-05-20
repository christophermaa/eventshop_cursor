import 'package:equatable/equatable.dart';

/// A base class for representing failures/errors in BLoC states or use case results.
/// This helps in abstracting raw exceptions from the UI layer and provides a 
/// consistent way to handle different types of failures.
///
/// Equatable is used for easy value comparison in BLoC states.
abstract class Failure extends Equatable {
  final String message;
  final StackTrace? stackTrace; // Optional: for debugging
  final dynamic originalException; // Optional: to store the root cause

  const Failure(this.message, {this.stackTrace, this.originalException});

  @override
  List<Object?> get props => [message, stackTrace, originalException];

  @override
  String toString() => 'Failure(message: $message)';
}

// --- Specific Failure Types ---

/// Represents a failure due to network issues (e.g., no connection, timeout, server error).
class NetworkFailure extends Failure {
  const NetworkFailure(String message, {StackTrace? stackTrace, dynamic originalException})
      : super(message, stackTrace: stackTrace, originalException: originalException);
}

/// Represents a failure due to issues with the local database or cache.
class LocalDatabaseFailure extends Failure {
  const LocalDatabaseFailure(String message, {StackTrace? stackTrace, dynamic originalException})
      : super(message, stackTrace: stackTrace, originalException: originalException);
}

/// Represents a failure during authentication (e.g., invalid credentials, token expired).
class AuthenticationFailure extends Failure {
  const AuthenticationFailure(String message, {StackTrace? stackTrace, dynamic originalException})
      : super(message, stackTrace: stackTrace, originalException: originalException);
}

/// Represents a failure due to invalid input data or validation errors.
class ValidationFailure extends Failure {
  final Map<String, String>? fieldErrors; // Optional: field-specific error messages

  const ValidationFailure(String message, {this.fieldErrors, StackTrace? stackTrace, dynamic originalException})
      : super(message, stackTrace: stackTrace, originalException: originalException);

  @override
  List<Object?> get props => super.props..add(fieldErrors);
}

/// Represents an unexpected or unknown failure.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(String message, {StackTrace? stackTrace, dynamic originalException})
      : super(message, stackTrace: stackTrace, originalException: originalException);
}

/// Represents a failure originating from the server (e.g., Supabase PostgrestException, StorageException).
class ServerFailure extends Failure {
  const ServerFailure(String message, {StackTrace? stackTrace, dynamic originalException})
      : super(message, stackTrace: stackTrace, originalException: originalException);
}

// Example: You might have a helper function in your repositories or use cases
// to convert AppExceptions to Failures:
// Failure handleException(AppException exception) {
//   if (exception is NetworkException) {
//     return NetworkFailure(exception.toString(), originalException: exception);
//   }
//   // ... other mappings
//   return UnexpectedFailure(exception.toString(), originalException: exception);
// } 