part of 'signup_bloc.dart';
// Equatable import will be in signup_bloc.dart

enum SignupStatus { initial, loading, success, failure, validationFailure }

class SignupState extends Equatable {
  const SignupState({
    this.status = SignupStatus.initial,
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.fullName = '',
    this.isValid = false,
    this.errorMessage,
  });

  final SignupStatus status;
  final String email;
  final String password;
  final String confirmPassword;
  final String fullName;
  final bool isValid;
  final String? errorMessage;

  SignupState copyWith({
    SignupStatus? status,
    String? email,
    String? password,
    String? confirmPassword,
    String? fullName,
    bool? isValid,
    String? errorMessage,
  }) {
    return SignupState(
      status: status ?? this.status,
      email: email ?? this.email,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      fullName: fullName ?? this.fullName,
      isValid: isValid ?? this.isValid,
      errorMessage: errorMessage ?? this.errorMessage, // Ensure this can be nulled out
    );
  }

  @override
  List<Object?> get props => [
        status,
        email,
        password,
        confirmPassword,
        fullName,
        isValid,
        errorMessage,
      ];
} 