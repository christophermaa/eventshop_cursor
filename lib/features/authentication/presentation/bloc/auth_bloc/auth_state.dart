part of 'auth_bloc.dart';
// Imports will be in auth_bloc.dart

enum AuthStatus { unknown, authenticated, unauthenticated, needsOnboarding }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel user;
  final String? message; // For errors or informational messages

  const AuthState._({
    this.status = AuthStatus.unknown,
    this.user = UserModel.empty,
    this.message,
  });

  const AuthState.unknown() : this._();

  const AuthState.authenticated(UserModel user) : this._(status: AuthStatus.authenticated, user: user);
  
  // Use this state if user is authenticated but onboarding is not complete.
  const AuthState.needsOnboarding(UserModel user) : this._(status: AuthStatus.needsOnboarding, user: user);

  const AuthState.unauthenticated({String? message}) : this._(status: AuthStatus.unauthenticated, message: message);

  @override
  List<Object?> get props => [status, user, message];
} 