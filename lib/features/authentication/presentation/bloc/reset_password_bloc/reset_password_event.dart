part of 'reset_password_bloc.dart';

abstract class ResetPasswordEvent extends Equatable {
  const ResetPasswordEvent();

  @override
  List<Object> get props => [];
}

/// Event for when the new password input changes.
class ResetPasswordNewPasswordChanged extends ResetPasswordEvent {
  const ResetPasswordNewPasswordChanged(this.newPassword);

  final String newPassword;

  @override
  List<Object> get props => [newPassword];
}

/// Event for when the confirm password input changes.
class ResetPasswordConfirmPasswordChanged extends ResetPasswordEvent {
  const ResetPasswordConfirmPasswordChanged(this.confirmPassword);

  final String confirmPassword;

  @override
  List<Object> get props => [confirmPassword];
}

/// Event for when the reset password form is submitted.
class ResetPasswordSubmitted extends ResetPasswordEvent {
  const ResetPasswordSubmitted();
} 