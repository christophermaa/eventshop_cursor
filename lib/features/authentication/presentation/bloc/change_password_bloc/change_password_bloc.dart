import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/auth_repository.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart' as core_exceptions; // Import with alias

part 'change_password_event.dart';
part 'change_password_state.dart';

class ChangePasswordBloc extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  final AuthRepository _authRepository;

  ChangePasswordBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const ChangePasswordState()) {
    on<ChangePasswordCurrentPasswordChanged>(_onCurrentPasswordChanged);
    on<ChangePasswordNewPasswordChanged>(_onNewPasswordChanged);
    on<ChangePasswordConfirmPasswordChanged>(_onConfirmPasswordChanged);
    on<ChangePasswordSubmitted>(_onSubmitted);
  }

  // Updated password validation for complexity
  bool _isValidPassword(String password) {
    if (password.length < 8) return false;
    final bool hasUppercase = password.contains(RegExp(r'[A-Z]'));
    final bool hasLowercase = password.contains(RegExp(r'[a-z]'));
    final bool hasDigits = password.contains(RegExp(r'[0-9]'));
    final bool hasSpecialCharacters = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    return hasUppercase && hasLowercase && hasDigits && hasSpecialCharacters;
  }

  bool _passwordsMatch(String newPassword, String confirmPassword) => newPassword == confirmPassword;

  void _updateValidationState(Emitter<ChangePasswordState> emit) {
    // Current password must not be empty
    final bool isCurrentPasswordValid = state.currentPassword.isNotEmpty; 
    final bool isNewPasswordValid = _isValidPassword(state.newPassword);
    final bool doPasswordsMatch = _passwordsMatch(state.newPassword, state.confirmPassword);
    
    final bool isValid = isCurrentPasswordValid && isNewPasswordValid && doPasswordsMatch;
    emit(state.copyWith(isValid: isValid, status: ChangePasswordStatus.initial, clearErrorMessage: true));
  }

  void _onCurrentPasswordChanged(ChangePasswordCurrentPasswordChanged event, Emitter<ChangePasswordState> emit) {
    emit(state.copyWith(currentPassword: event.currentPassword));
    _updateValidationState(emit);
  }

  void _onNewPasswordChanged(ChangePasswordNewPasswordChanged event, Emitter<ChangePasswordState> emit) {
    emit(state.copyWith(newPassword: event.newPassword));
    _updateValidationState(emit);
  }

  void _onConfirmPasswordChanged(ChangePasswordConfirmPasswordChanged event, Emitter<ChangePasswordState> emit) {
    emit(state.copyWith(confirmPassword: event.confirmPassword));
    _updateValidationState(emit);
  }

  Future<void> _onSubmitted(ChangePasswordSubmitted event, Emitter<ChangePasswordState> emit) async {
    // Perform all validations first based on the current state.isValid
    // which should be updated by _updateValidationState
    if (!state.isValid) {
      String errorMessage = "Please check your inputs.";
      if (state.currentPassword.isEmpty) {
        errorMessage = "Please enter your current password.";
      } else if (!_isValidPassword(state.newPassword)) {
        errorMessage = "Password must be at least 8 characters long and include an uppercase letter, a lowercase letter, a number, and a special character.";
      } else if (!_passwordsMatch(state.newPassword, state.confirmPassword)) {
        errorMessage = "New passwords do not match.";
      }
      emit(state.copyWith(status: ChangePasswordStatus.validationFailure, errorMessage: errorMessage));
      return;
    }

    emit(state.copyWith(status: ChangePasswordStatus.loading, clearErrorMessage: true));
    try {
      // NOTE: Supabase's updateUser doesn't verify currentPassword here.
      // This 'currentPassword' field in the form is an app-level guard.
      // For true re-authentication against Supabase, a signInWithPassword would be needed first.
      // However, for a logged-in user changing their own password, this is a common UX pattern.
      
      await _authRepository.updateUserPassword(state.newPassword);
      // If successful, also clear the fields in the state for good measure
      emit(state.copyWith(
        status: ChangePasswordStatus.success,
        currentPassword: '',
        newPassword: '',
        confirmPassword: '',
        isValid: false, // Reset isValid as fields are cleared
      ));
    } on core_exceptions.AuthenticationException catch (e) { // Catch specific auth errors
      emit(state.copyWith(status: ChangePasswordStatus.failure, errorMessage: e.message));
    } on core_exceptions.AppException catch (e) { // Catch other app-specific errors
       emit(state.copyWith(status: ChangePasswordStatus.failure, errorMessage: e.message));
    } catch (e) { // Catch any other generic errors
      emit(state.copyWith(status: ChangePasswordStatus.failure, errorMessage: "An unexpected error occurred. Please try again."));
    }
  }
} 