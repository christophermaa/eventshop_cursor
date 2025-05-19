part of 'reset_password_bloc.dart';

enum ResetPasswordStatus { initial, loading, success, failure, validationFailure }

@immutable
class ResetPasswordState extends Equatable {
  const ResetPasswordState({
    this.status = ResetPasswordStatus.initial,
    this.newPassword = '',
    this.confirmPassword = '',
    this.isValid = false,
    this.errorMessage,
  });

  final ResetPasswordStatus status;
  final String newPassword;
  final String confirmPassword;
  final bool isValid;
  final String? errorMessage;

  ResetPasswordState copyWith({
    ResetPasswordStatus? status,
    String? newPassword,
    String? confirmPassword,
    bool? isValid,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return ResetPasswordState(
      status: status ?? this.status,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      isValid: isValid ?? this.isValid,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, newPassword, confirmPassword, isValid, errorMessage];
} 