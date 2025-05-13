part of 'change_password_bloc.dart';

abstract class ChangePasswordEvent extends Equatable {
  const ChangePasswordEvent();
  @override
  List<Object> get props => [];
}

class ChangePasswordCurrentPasswordChanged extends ChangePasswordEvent {
  final String currentPassword;
  const ChangePasswordCurrentPasswordChanged(this.currentPassword);
  @override
  List<Object> get props => [currentPassword];
}

class ChangePasswordNewPasswordChanged extends ChangePasswordEvent {
  final String newPassword;
  const ChangePasswordNewPasswordChanged(this.newPassword);
  @override
  List<Object> get props => [newPassword];
}

class ChangePasswordConfirmPasswordChanged extends ChangePasswordEvent {
  final String confirmPassword;
  const ChangePasswordConfirmPasswordChanged(this.confirmPassword);
  @override
  List<Object> get props => [confirmPassword];
}

class ChangePasswordSubmitted extends ChangePasswordEvent {
  const ChangePasswordSubmitted();
} 