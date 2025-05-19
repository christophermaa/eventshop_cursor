import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart'; // For @immutable in state
import '../../../data/models/user_model.dart'; // For UserModel in state
import '../../../../../core/error_handling/app_exception.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../presentation/bloc/auth_bloc/auth_bloc.dart';

part 'onboarding_event.dart';
part 'onboarding_state.dart';

/// BLoC responsible for managing the multi-step onboarding process.
/// It handles events related to submitting onboarding data (profile details,
/// consents, preferences) and updating the user's profile accordingly.
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final AuthRepository _authRepository;
  final AuthBloc _authBloc; // To inform about onboarding completion

  /// Creates an [OnboardingBloc].
  ///
  /// Requires an [AuthRepository] to interact with the authentication and user profile data.
  /// Also requires an [AuthBloc] to inform about onboarding completion.
  OnboardingBloc({
    required AuthRepository authRepository,
    required AuthBloc authBloc,
  })  : _authRepository = authRepository,
        _authBloc = authBloc,
        super(const OnboardingState()) {
    on<OnboardingLoadCurrentStep>(_onOnboardingLoadCurrentStep);
    on<OnboardingProfileDetailsSubmitted>(_onOnboardingProfileDetailsSubmitted);
    on<OnboardingConsentsSubmitted>(_onOnboardingConsentsSubmitted);
    on<OnboardingPreferencesSubmitted>(_onOnboardingPreferencesSubmitted);
    on<OnboardingStepCompleted>(_onOnboardingStepCompleted);
    on<OnboardingSkipped>(_onOnboardingSkipped);
    on<OnboardingPreviousStepRequested>(_onOnboardingPreviousStepRequested);

    // Handlers for live data updates
    on<OnboardingProfileDataChanged>(_onOnboardingProfileDataChanged);
    on<OnboardingPreferencesDataChanged>(_onOnboardingPreferencesDataChanged);
    on<OnboardingConsentsDataChanged>(_onOnboardingConsentsDataChanged);
  }

  /// Handles the [OnboardingLoadCurrentStep] event.
  /// Determines the current step based on user data or defaults to the first step.
  void _onOnboardingLoadCurrentStep(
    OnboardingLoadCurrentStep event,
    Emitter<OnboardingState> emit,
  ) {
    // Start at profile details (step 0)
    emit(state.copyWith(currentStep: 0, status: OnboardingStatus.profileDetails));
  }

  /// Handles the [OnboardingProfileDetailsSubmitted] event.
  /// Submits the collected profile details (first name, last name, etc.)
  /// to the [AuthRepository].
  Future<void> _onOnboardingProfileDetailsSubmitted(
    OnboardingProfileDetailsSubmitted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final userId = _authRepository.currentUser?.id;
      if (userId == null) {
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'User not authenticated.'));
        return;
      }
      await _authRepository.updateUserProfile(
        userId: userId,
        firstName: event.firstName,
        lastName: event.lastName,
        phoneNumber: event.phoneNumber,
        dateOfBirth: event.dateOfBirth,
      );

      print('[OnboardingBloc] Profile Details Submitted. Emitting OnboardingStatus.preferences, currentStep: 1');
      // New flow: Profile -> Preferences
      emit(state.copyWith(status: OnboardingStatus.preferences, currentStep: 1)); 
    } catch (e) {
      print('OnboardingBloc._onOnboardingProfileDetailsSubmitted Exception: ${e.toString()}');
      emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      // Fallback to current step on error
      emit(state.copyWith(status: OnboardingStatus.profileDetails, currentStep: 0)); 
    }
  }

  /// Handles the [OnboardingConsentsSubmitted] event.
  /// Submits the user's consent choices (ToS, privacy, marketing) to the [AuthRepository].
  Future<void> _onOnboardingConsentsSubmitted(
    OnboardingConsentsSubmitted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final userId = _authRepository.currentUser?.id;
      if (userId == null) {
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'User not authenticated.'));
        return;
      }

      if (event.termsAccepted) {
        await _authRepository.acceptTerms();
      } else {
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'Terms and Conditions must be accepted.'));
        // Fallback to current step (consents) on error
        emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 2)); 
        return;
      }

      if (event.privacyPolicyAccepted) {
        await _authRepository.acceptPrivacyPolicy();
      } else {
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'Privacy Policy must be accepted.'));
        // Fallback to current step (consents) on error
        emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 2)); 
        return;
      }
      
      await _authRepository.updateUserSettings(userId, {
        'email_newsletter_general': event.marketingConsent,
      });
      
      // Consents is now the FINAL step before completion
      await _authRepository.setOnboardingCompleted(userId);
      print('[OnboardingBloc] Consents Submitted & Onboarding Completed. Fetching updated user model for AuthBloc.');
      final updatedUserModel = await _authRepository.fetchUserProfile(userId);
      _authBloc.add(AuthUserProfileUpdated(updatedUserModel));
      
      print('[OnboardingBloc] Emitting OnboardingStatus.complete, currentStep: 3');
      emit(state.copyWith(status: OnboardingStatus.complete, currentStep: 3));
    } catch (e) {
      print('OnboardingBloc._onOnboardingConsentsSubmitted Exception: ${e.toString()}');
      emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      // Fallback to current step (consents) on error
      emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 2)); 
    }
  }

  /// Handles the [OnboardingPreferencesSubmitted] event.
  /// Submits the user's preferences (language, theme, interests) to the [AuthRepository].
  Future<void> _onOnboardingPreferencesSubmitted(
    OnboardingPreferencesSubmitted event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
    try {
      final userId = _authRepository.currentUser?.id;
      if (userId == null) {
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'User not authenticated.'));
        return;
      }

      if ((event.homeCity != null && event.homeCity!.isNotEmpty) || 
          (event.countryCode != null && event.countryCode!.isNotEmpty)) {
        await _authRepository.updateUserProfile(
          userId: userId,
          homeCity: event.homeCity?.isNotEmpty == true ? event.homeCity : null,
          homeCountryCode: event.countryCode?.isNotEmpty == true ? event.countryCode : null,
        );
      }

      final settingsToUpdate = <String, dynamic>{};
      if (event.language != null) {
        settingsToUpdate['preferred_language'] = event.language;
      }
      if (event.themeMode != null) {
        settingsToUpdate['preferred_color_mode'] = event.themeMode;
      }

      if (settingsToUpdate.isNotEmpty) {
        await _authRepository.updateUserSettings(userId, settingsToUpdate);
      }
      
      // DO NOT set onboarding completed here anymore. Moved to _onOnboardingConsentsSubmitted.
      // DO NOT notify AuthBloc here anymore. Moved to _onOnboardingConsentsSubmitted.

      print('[OnboardingBloc] Preferences Submitted. Emitting OnboardingStatus.consents, currentStep: 2');
      // New flow: Preferences -> Consents
      emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 2)); 

    } catch (e) {
      print('OnboardingBloc._onOnboardingPreferencesSubmitted Exception: ${e.toString()}');
      emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      // Fallback to current step (preferences) on error
      emit(state.copyWith(status: OnboardingStatus.preferences, currentStep: 1)); 
    }
  }

  /// Handles the [OnboardingStepCompleted] event.
  /// Moves the onboarding process to the next step or completes it.
  void _onOnboardingStepCompleted(
    OnboardingStepCompleted event,
    Emitter<OnboardingState> emit,
  ) {
    final nextStep = event.completedStep + 1;
    OnboardingStatus nextStatus;
    // Adjusted logic for new flow
    if (nextStep == 1) nextStatus = OnboardingStatus.preferences;  // After profile (0) -> preferences (1)
    else if (nextStep == 2) nextStatus = OnboardingStatus.consents;    // After preferences (1) -> consents (2)
    else if (nextStep >=3) nextStatus = OnboardingStatus.complete;    // After consents (2) -> complete (3)
    else nextStatus = OnboardingStatus.profileDetails; 

    emit(state.copyWith(currentStep: nextStep, status: nextStatus));
     if (nextStatus == OnboardingStatus.complete) {
       final userId = _authRepository.currentUser?.id;
       if (userId != null) {
         // Ensure AuthBloc is notified if not already handled by submit preferences
          _authRepository.fetchUserProfile(userId).then((user) {
            _authBloc.add(AuthUserProfileUpdated(user));
          });
       }
    }
  }

  /// Handles the [OnboardingSkipped] event.
  /// Sets onboarding as completed and emits success state.
  Future<void> _onOnboardingSkipped(
    OnboardingSkipped event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(state.copyWith(status: OnboardingStatus.loading));
     final userId = _authRepository.currentUser?.id;
    // Even if skipped, we might need to mark onboarding as "completed"
    // to prevent user from being stuck in the onboarding loop.
    // Alternatively, have a "skipped_onboarding_at" field.
    // For now, treat skip as complete for routing purposes.
    if (userId != null) {
      try {
        await _authRepository.setOnboardingCompleted(userId);
        final updatedUserModel = await _authRepository.fetchUserProfile(userId);
        _authBloc.add(AuthUserProfileUpdated(updatedUserModel));
        emit(state.copyWith(status: OnboardingStatus.complete));
      } catch (e) {
         print('OnboardingBloc._onOnboardingSkipped Exception: ${e.toString()}');
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      }
    } else {
       emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'User not found for skipping.'));
    }
  }

  /// Handles the [OnboardingPreviousStepRequested] event.
  /// Updates the BLoC state to reflect the previous step in the onboarding flow.
  /// The UI listeners are responsible for triggering the actual navigation.
  void _onOnboardingPreviousStepRequested(
    OnboardingPreviousStepRequested event,
    Emitter<OnboardingState> emit,
  ) {
    print('[OnboardingBloc] Previous step requested. Current OnboardingStatus: ${state.status}, Current step: ${state.currentStep}');
    // Current flow: Profile (0) -> Preferences (1) -> Consents (2) -> Complete (3)
    switch (state.status) {
      case OnboardingStatus.consents: // If current is Consents (step 2)
        // Target is Preferences (step 1)
        print('[OnboardingBloc] Moving state from Consents to Preferences');
        emit(state.copyWith(status: OnboardingStatus.preferences, currentStep: 1, errorMessage: null));
        break;
      case OnboardingStatus.preferences: // If current is Preferences (step 1)
        // Target is Profile Details (step 0)
        print('[OnboardingBloc] Moving state from Preferences to ProfileDetails');
        emit(state.copyWith(status: OnboardingStatus.profileDetails, currentStep: 0, errorMessage: null));
        break;
      // No action needed for ProfileDetails, as back navigation from there would typically pop the OnboardingShell
      // or be handled by GoRouter popping to a previous route (e.g., OTP screen).
      default:
        print('[OnboardingBloc] No specific previous step action defined for status: ${state.status}');
        break;
    }
  }

  // --- Handlers for live data updates ---

  void _onOnboardingProfileDataChanged(
    OnboardingProfileDataChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(
      firstName: event.firstName ?? state.firstName,
      lastName: event.lastName ?? state.lastName,
      phoneNumber: event.phoneNumber ?? state.phoneNumber, // Consider nullability carefully
      dateOfBirth: event.dateOfBirth ?? state.dateOfBirth,
    ));
  }

  void _onOnboardingPreferencesDataChanged(
    OnboardingPreferencesDataChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(
      language: event.language ?? state.language,
      themeMode: event.themeMode ?? state.themeMode,
      homeCountryCode: event.countryCode ?? state.homeCountryCode,
    ));
  }

  void _onOnboardingConsentsDataChanged(
    OnboardingConsentsDataChanged event,
    Emitter<OnboardingState> emit,
  ) {
    emit(state.copyWith(
      termsAccepted: event.termsAccepted ?? state.termsAccepted,
      privacyPolicyAccepted: event.privacyPolicyAccepted ?? state.privacyPolicyAccepted,
      marketingConsent: event.marketingConsent ?? state.marketingConsent,
    ));
  }
} 