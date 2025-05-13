part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Event triggered when the Supabase auth state changes.
class AuthUserStateChanged extends AuthEvent {
  final UserModel user;
  const AuthUserStateChanged(this.user);

  @override
  List<Object?> get props => [user];
}

/// Event triggered when the user requests to sign out.
class AuthSignOutRequested extends AuthEvent {}

/// Event triggered when user profile needs to be updated (e.g., after onboarding)
class AuthUserProfileUpdated extends AuthEvent {
  final UserModel user;
  const AuthUserProfileUpdated(this.user);

  @override
  List<Object?> get props => [user];
} 