import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/auth_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthRepository _authRepository;

  LoginBloc({required AuthRepository authRepository}) 
    : _authRepository = authRepository,
      super(const LoginState()) {
    on<LoginEmailChanged>(_onEmailChanged);
    on<LoginPasswordChanged>(_onPasswordChanged);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LoginWithGoogleRequested>(_onLoginWithGoogleRequested);
  }

  // Basic email validation (can be improved with regex)
  bool _isValidEmail(String email) => email.contains('@') && email.length > 5;
  // Basic password validation (can be improved)
  bool _isValidPassword(String password) => password.length >= 6;

  void _onEmailChanged(LoginEmailChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      email: event.email,
      isValid: _isValidEmail(event.email) && _isValidPassword(state.password),
      status: LoginStatus.initial,
      errorMessage: null, // Clear previous error
    ));
  }

  void _onPasswordChanged(LoginPasswordChanged event, Emitter<LoginState> emit) {
    emit(state.copyWith(
      password: event.password,
      isValid: _isValidEmail(state.email) && _isValidPassword(event.password),
      status: LoginStatus.initial,
      errorMessage: null, // Clear previous error
    ));
  }

  Future<void> _onLoginSubmitted(LoginSubmitted event, Emitter<LoginState> emit) async {
    if (!state.isValid) {
      emit(state.copyWith(status: LoginStatus.validationFailure, errorMessage: "Invalid email or password."));
      return;
    }
    emit(state.copyWith(status: LoginStatus.loading, errorMessage: null));
    try {
      await _authRepository.signInWithEmailAndPassword(
        email: state.email,
        password: state.password,
      );
      emit(state.copyWith(status: LoginStatus.success));
    } catch (e) {
      emit(state.copyWith(status: LoginStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onLoginWithGoogleRequested(LoginWithGoogleRequested event, Emitter<LoginState> emit) async {
    emit(state.copyWith(status: LoginStatus.loading, errorMessage: null));
    try {
      await _authRepository.signInWithGoogle();
      // AuthBloc will pick up the state change from its stream listener
      emit(state.copyWith(status: LoginStatus.success)); 
    } catch (e) {
      emit(state.copyWith(status: LoginStatus.failure, errorMessage: e.toString()));
    }
  }
} 