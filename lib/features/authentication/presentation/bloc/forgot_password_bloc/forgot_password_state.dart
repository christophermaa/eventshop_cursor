part of 'forgot_password_bloc.dart';

enum ForgotPasswordStatus { initial, loading, success, failure, validationFailure }

class ForgotPasswordState extends Equatable {
  final String email;
  final ForgotPasswordStatus status;
  final String? errorMessage;
  final bool isValid;

  const ForgotPasswordState({
    this.email = '',
    this.status = ForgotPasswordStatus.initial,
    this.errorMessage,
    this.isValid = false,
  });

  ForgotPasswordState copyWith({
    String? email,
    ForgotPasswordStatus? status,
    String? errorMessage,
    bool? isValid,
    bool? clearErrorMessage, // Added to control error message clearing
  }) {
    return ForgotPasswordState(
      email: email ?? this.email,
      status: status ?? this.status,
      errorMessage: clearErrorMessage == true ? null : errorMessage ?? this.errorMessage,
      isValid: isValid ?? this.isValid,
    );
  }

  @override
  List<Object?> get props => [email, status, errorMessage, isValid];
} 