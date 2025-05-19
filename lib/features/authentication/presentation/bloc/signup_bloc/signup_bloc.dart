import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/models/user_model.dart'; // For creating UserModel after signup
import 'package:supabase_flutter/supabase_flutter.dart' show User; // For Supabase user object

part 'signup_event.dart';
part 'signup_state.dart';

class SignupBloc extends Bloc<SignupEvent, SignupState> {
  final AuthRepository _authRepository;

  SignupBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const SignupState()) {
    on<SignupEmailChanged>(_onEmailChanged);
    on<SignupPasswordChanged>(_onPasswordChanged);
    on<SignupConfirmPasswordChanged>(_onConfirmPasswordChanged);
    on<SignupFullNameChanged>(_onFullNameChanged);
    on<SignupSubmitted>(_onSignupSubmitted);
    on<SignupWithGoogleRequested>(_onSignupWithGoogleRequested);
  }

  bool _isValidEmail(String email) => email.contains('@') && email.length > 5;
  bool _isValidPassword(String password) => password.length >= 6;
  bool _passwordsMatch(String password, String confirmPassword) => password == confirmPassword;
  bool _isValidFullName(String fullName) => fullName.isNotEmpty;

  void _updateValidationState(Emitter<SignupState> emit) {
    final bool isValid = _isValidEmail(state.email) &&
                         _isValidPassword(state.password) &&
                         _passwordsMatch(state.password, state.confirmPassword) &&
                         _isValidFullName(state.fullName);
    emit(state.copyWith(isValid: isValid, status: SignupStatus.initial, errorMessage: null));
  }

  void _onEmailChanged(SignupEmailChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(email: event.email));
    _updateValidationState(emit);
  }

  void _onPasswordChanged(SignupPasswordChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(password: event.password));
    _updateValidationState(emit);
  }

  void _onConfirmPasswordChanged(SignupConfirmPasswordChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(confirmPassword: event.confirmPassword));
    _updateValidationState(emit);
  }

  void _onFullNameChanged(SignupFullNameChanged event, Emitter<SignupState> emit) {
    emit(state.copyWith(fullName: event.fullName));
    _updateValidationState(emit);
  }

  Future<void> _onSignupSubmitted(SignupSubmitted event, Emitter<SignupState> emit) async {
    if (!state.isValid) {
      emit(state.copyWith(status: SignupStatus.validationFailure, errorMessage: "Please check your inputs."));
      // More specific error messages can be set based on which validation fails
      if (!_isValidEmail(state.email)) {
          emit(state.copyWith(status: SignupStatus.validationFailure, errorMessage: "Invalid email format."));
      } else if (!_isValidPassword(state.password)) {
          emit(state.copyWith(status: SignupStatus.validationFailure, errorMessage: "Password must be at least 6 characters."));
      } else if (!_passwordsMatch(state.password, state.confirmPassword)) {
          emit(state.copyWith(status: SignupStatus.validationFailure, errorMessage: "Passwords do not match."));
      } else if (!_isValidFullName(state.fullName)) {
          emit(state.copyWith(status: SignupStatus.validationFailure, errorMessage: "Full name cannot be empty."));
      }
      return;
    }
    emit(state.copyWith(status: SignupStatus.loading, errorMessage: null));
    try {
      User? supabaseUser = await _authRepository.signUp(
        email: state.email,
        password: state.password,
        data: { 'full_name': state.fullName }
      );

      if (supabaseUser != null) {
        // The database trigger `handle_new_auth_user_to_profile` will now use the
        // 'full_name' from the user_metadata passed during signUp to populate the profiles table.
        // No explicit client-side updateUserProfile call for initial fullName is needed here.
        
        // Supabase by default sends a confirmation email for OTP or email link verification.
        // The user is in a pending state until verified.
        // We emit success here to indicate to the UI to proceed to OTP screen.
        emit(state.copyWith(status: SignupStatus.success));
      } else {
        // This case should ideally be caught by AuthException from signUp if user is null
        emit(state.copyWith(status: SignupStatus.failure, errorMessage: "Signup failed: No user returned."));
      }
    } catch (e) {
      emit(state.copyWith(status: SignupStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onSignupWithGoogleRequested(
    SignupWithGoogleRequested event,
    Emitter<SignupState> emit,
  ) async {
    emit(state.copyWith(status: SignupStatus.loading, errorMessage: null));
    try {
      await _authRepository.signInWithGoogle();
      // On successful OAuth, Supabase handles user creation if new, or login if existing.
      // The AuthBloc will receive an onAuthStateChange event from Supabase client,
      // which will then update the app's auth state and trigger navigation (e.g., to onboarding or home).
      // So, SignupBloc itself doesn't need to emit SignupStatus.success here explicitly for OAuth,
      // as the global AuthBloc will take over.
      // We can emit an intermediate success or just clear loading if needed, but often not required.
      // For now, we'll assume AuthBloc handles the next steps.
      // To prevent the SignupScreen from showing its own success/failure message specific to email/pass signup:
      // we can emit a specific status like SignupStatus.oauthInProgress, or simply revert to initial.
      // Or, rely on the fact that successful Google sign-in will navigate away via AuthBloc.
      print('[SignupBloc] Google Sign-In attempt initiated. AuthBloc will handle further state.');
      // No explicit state.success needed here as AuthBloc will handle it.
      // If navigation doesn't happen quickly, consider an intermediate state or clearing loading.
      emit(state.copyWith(status: SignupStatus.initial)); // Or a new status like .oauthRedirect
    } catch (e) {
      print('[SignupBloc] Google Sign-In Error: ${e.toString()}');
      emit(state.copyWith(status: SignupStatus.failure, errorMessage: e.toString()));
    }
  }
} 