import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart'; // For @immutable

import '../../../data/repositories/auth_repository.dart';
import '../../../../../core/error_handling/app_exception.dart';

part 'reset_password_event.dart';
part 'reset_password_state.dart';

class ResetPasswordBloc extends Bloc<ResetPasswordEvent, ResetPasswordState> {
  final AuthRepository _authRepository;

  ResetPasswordBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const ResetPasswordState()) {
    on<ResetPasswordNewPasswordChanged>(_onNewPasswordChanged);
    on<ResetPasswordConfirmPasswordChanged>(_onConfirmPasswordChanged);
    on<ResetPasswordSubmitted>(_onSubmitted);
  }

  // Basic password validation (at least 6 characters)
  bool _isValidPassword(String password) => password.length >= 6;

  // Check if passwords match
  bool _passwordsMatch(String newPassword, String confirmPassword) => newPassword == confirmPassword;

  void _updateValidationState(Emitter<ResetPasswordState> emit) {
    final bool isPasswordValid = _isValidPassword(state.newPassword);
    final bool doPasswordsMatch = _passwordsMatch(state.newPassword, state.confirmPassword);
    final bool isFormValid = isPasswordValid && doPasswordsMatch;
    
    emit(state.copyWith(
      isValid: isFormValid,
      status: ResetPasswordStatus.initial, // Reset status on validation change
      clearErrorMessage: true,
    ));
  }

  void _onNewPasswordChanged(ResetPasswordNewPasswordChanged event, Emitter<ResetPasswordState> emit) {
    emit(state.copyWith(newPassword: event.newPassword));
    _updateValidationState(emit);
  }

  void _onConfirmPasswordChanged(ResetPasswordConfirmPasswordChanged event, Emitter<ResetPasswordState> emit) {
    emit(state.copyWith(confirmPassword: event.confirmPassword));
    _updateValidationState(emit);
  }

  Future<void> _onSubmitted(ResetPasswordSubmitted event, Emitter<ResetPasswordState> emit) async {
    if (!state.isValid) {
      String errorMessage = 'Please ensure passwords meet the requirements and match.';
      if (!_isValidPassword(state.newPassword)) {
        errorMessage = 'Password must be at least 6 characters long.';
      } else if (!_passwordsMatch(state.newPassword, state.confirmPassword)) {
        errorMessage = 'Passwords do not match.';
      }
      emit(state.copyWith(status: ResetPasswordStatus.validationFailure, errorMessage: errorMessage));
      return;
    }

    emit(state.copyWith(status: ResetPasswordStatus.loading, clearErrorMessage: true));
    try {
      // The Supabase client should have the recovery session if user came via link
      await _authRepository.updateUserPassword(state.newPassword);
      emit(state.copyWith(status: ResetPasswordStatus.success));
    } on UnauthorizedException catch (e) {
      emit(state.copyWith(status: ResetPasswordStatus.failure, errorMessage: 'Password reset session is invalid or expired. Please try requesting a new password reset link.'));
    } on AuthenticationException catch (e) {
      emit(state.copyWith(status: ResetPasswordStatus.failure, errorMessage: e.message));
    } catch (e) {
      emit(state.copyWith(status: ResetPasswordStatus.failure, errorMessage: 'An unexpected error occurred: ${e.toString()}'));
    }
  }
} 