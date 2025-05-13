part of 'change_password_bloc.dart';

enum ChangePasswordStatus { initial, loading, success, failure, validationFailure }

class ChangePasswordState extends Equatable {
  final String currentPassword; // Optional: Supabase doesn't strictly need it for update, but good practice
  final String newPassword;
  final String confirmPassword;
  final ChangePasswordStatus status;
  final String? errorMessage;
  final bool isValid;

  const ChangePasswordState({
    this.currentPassword = '',
    this.newPassword = '',
    this.confirmPassword = '',
    this.status = ChangePasswordStatus.initial,
    this.errorMessage,
    this.isValid = false,
  });

  ChangePasswordState copyWith({
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
    ChangePasswordStatus? status,
    String? errorMessage,
    bool? isValid,
    bool? clearErrorMessage,
  }) {
    return ChangePasswordState(
      currentPassword: currentPassword ?? this.currentPassword,
      newPassword: newPassword ?? this.newPassword,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      status: status ?? this.status,
      errorMessage: clearErrorMessage == true ? null : errorMessage ?? this.errorMessage,
      isValid: isValid ?? this.isValid,
    );
  }

  @override
  List<Object?> get props => [currentPassword, newPassword, confirmPassword, status, errorMessage, isValid];
} 