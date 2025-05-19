part of 'signup_bloc.dart';

abstract class SignupEvent extends Equatable {
  const SignupEvent();

  @override
  List<Object> get props => [];
}

class SignupEmailChanged extends SignupEvent {
  const SignupEmailChanged(this.email);
  final String email;
  @override
  List<Object> get props => [email];
}

class SignupPasswordChanged extends SignupEvent {
  const SignupPasswordChanged(this.password);
  final String password;
  @override
  List<Object> get props => [password];
}

class SignupConfirmPasswordChanged extends SignupEvent {
  const SignupConfirmPasswordChanged(this.confirmPassword);
  final String confirmPassword;
  @override
  List<Object> get props => [confirmPassword];
}

class SignupFullNameChanged extends SignupEvent {
  const SignupFullNameChanged(this.fullName);
  final String fullName;
  @override
  List<Object> get props => [fullName];
}

class SignupSubmitted extends SignupEvent {
  const SignupSubmitted();
}

/// Event triggered when the user requests to sign up using Google OAuth.
class SignupWithGoogleRequested extends SignupEvent {
  const SignupWithGoogleRequested();
} 