import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/auth_repository.dart';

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

  // Basic validation rules
  bool _isValidPassword(String password) => password.length >= 6;
  bool _passwordsMatch(String newPassword, String confirmPassword) => newPassword == confirmPassword;

  void _updateValidationState(Emitter<ChangePasswordState> emit) {
    final bool isValid = _isValidPassword(state.newPassword) &&
                         _passwordsMatch(state.newPassword, state.confirmPassword);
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
    if (!_isValidPassword(state.newPassword)) {
        emit(state.copyWith(status: ChangePasswordStatus.validationFailure, errorMessage: "New password must be at least 6 characters."));
        return;
    }
    if (!_passwordsMatch(state.newPassword, state.confirmPassword)) {
        emit(state.copyWith(status: ChangePasswordStatus.validationFailure, errorMessage: "New passwords do not match."));
        return;
    }

    emit(state.copyWith(status: ChangePasswordStatus.loading, clearErrorMessage: true));
    try {
      await _authRepository.updateUserPassword(state.newPassword);
      emit(state.copyWith(status: ChangePasswordStatus.success));
    } catch (e) {
      emit(state.copyWith(status: ChangePasswordStatus.failure, errorMessage: e.toString()));
    }
  }
} 