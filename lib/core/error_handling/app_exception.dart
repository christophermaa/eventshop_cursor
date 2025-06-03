// Global error management 

// Base class for all custom exceptions in the application.
// This allows for more specific error handling and a cleaner separation of concerns.
class AppException implements Exception {
  final String? message;
  final String? prefix;
  final StackTrace? stackTrace;

  AppException([this.message, this.prefix, this.stackTrace]);
  @override
  String toString() {
    String result = '';
    if (prefix != null) result += '$prefix ';
    if (message != null) result += message!;
    // if (stackTrace != null) result += '\n$stackTrace'; // Optional: include stacktrace
    return result.isEmpty ? 'AppException' : result;
  }
}

// --- Network Related Exceptions ---

/// Exception for errors occurring during network calls.
class NetworkException extends AppException {
  NetworkException([String? message, StackTrace? stackTrace]) 
    : super(message, 'Network Error:', stackTrace);
}

/// Specific exception for when a fetch data operation times out.
class FetchDataTimeoutException extends NetworkException {
  FetchDataTimeoutException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'Request timed out. Please check your internet connection.', stackTrace);
}

/// Specific exception for bad requests (e.g., 400 status code).
class BadRequestException extends NetworkException {
  final dynamic details; // Optional: To carry specific error details from API response
  BadRequestException([String? message, StackTrace? stackTrace, this.details]) 
    : super(message ?? 'Invalid request.', stackTrace);
}

/// Specific exception for unauthorized requests (e.g., 401 status code).
class UnauthorizedException extends NetworkException {
  UnauthorizedException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'Unauthorized. Please login again.', stackTrace);
}

/// Specific exception for forbidden requests (e.g., 403 status code).
class ForbiddenException extends NetworkException {
  ForbiddenException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'Access denied.', stackTrace);
}

/// Specific exception for when a resource is not found (e.g., 404 status code).
class NotFoundException extends NetworkException {
  NotFoundException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'Resource not found.', stackTrace);
}

/// Specific exception for server-side errors (e.g., 500 status code).
class InternalServerErrorException extends NetworkException {
  InternalServerErrorException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'An unexpected error occurred on the server.', stackTrace);
}

// --- Database Related Exceptions ---

/// Exception for errors occurring during database operations.
class DatabaseException extends AppException {
  DatabaseException([String? message, StackTrace? stackTrace]) 
    : super(message, 'Database Error:', stackTrace);
}

// --- Authentication Related Exceptions ---

/// Exception for errors occurring during authentication processes.
class AuthenticationException extends AppException {
  AuthenticationException([String? message, StackTrace? stackTrace]) 
    : super(message, 'Auth Error:', stackTrace);
}

/// Specific exception for invalid credentials during login.
class InvalidCredentialsException extends AuthenticationException {
  InvalidCredentialsException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'Invalid email or password.', stackTrace);
}

// --- Business Logic / Validation Exceptions ---

/// Exception for errors due to invalid input or business rule violations.
class ValidationException extends AppException {
  final Map<String, String>? fieldErrors; // Optional: for field-specific validation messages
  ValidationException([String? message, this.fieldErrors, StackTrace? stackTrace]) 
    : super(message ?? 'Validation failed.', 'Validation Error:', stackTrace);
}

// --- Other Generic Exceptions ---

/// Exception for general server-side (backend/RPC) errors that are not covered by more specific exceptions.
/// Use for application-level failures returned by backend logic, Supabase RPCs, etc.
class ServerException extends AppException {
  /// Optional error code (e.g., HTTP status, Postgres error code)
  final String? code;

  ServerException(String message, {this.code, StackTrace? stackTrace})
      : super(message, 'Server Error:', stackTrace);

  @override
  String toString() {
    final codePart = code != null ? ' (code: $code)' : '';
    return '[ServerException]$codePart: $message';
  }
}

/// For unexpected errors that don't fit other categories.
class UnexpectedException extends AppException {
  UnexpectedException([String? message, StackTrace? stackTrace]) 
    : super(message ?? 'An unexpected error occurred.', 'Unexpected Error:', stackTrace);
} 
