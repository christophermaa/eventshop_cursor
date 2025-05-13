import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/auth_repository.dart';

part 'forgot_password_event.dart';
part 'forgot_password_state.dart';

class ForgotPasswordBloc extends Bloc<ForgotPasswordEvent, ForgotPasswordState> {
  final AuthRepository _authRepository;

  ForgotPasswordBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const ForgotPasswordState()) {
    on<ForgotPasswordEmailChanged>(_onEmailChanged);
    on<ForgotPasswordSubmitted>(_onSubmitted);
  }

  bool _isValidEmail(String email) => email.contains('@') && email.length > 5;

  void _onEmailChanged(ForgotPasswordEmailChanged event, Emitter<ForgotPasswordState> emit) {
    final isValid = _isValidEmail(event.email);
    emit(state.copyWith(
      email: event.email,
      isValid: isValid,
      status: ForgotPasswordStatus.initial,
      clearErrorMessage: true,
    ));
  }

  Future<void> _onSubmitted(ForgotPasswordSubmitted event, Emitter<ForgotPasswordState> emit) async {
    if (!state.isValid) {
      emit(state.copyWith(status: ForgotPasswordStatus.validationFailure, errorMessage: "Please enter a valid email."));
      return;
    }
    emit(state.copyWith(status: ForgotPasswordStatus.loading, clearErrorMessage: true));
    try {
      await _authRepository.sendPasswordResetEmail(state.email);
      emit(state.copyWith(status: ForgotPasswordStatus.success));
    } catch (e) {
      emit(state.copyWith(status: ForgotPasswordStatus.failure, errorMessage: e.toString()));
    }
  }
} 