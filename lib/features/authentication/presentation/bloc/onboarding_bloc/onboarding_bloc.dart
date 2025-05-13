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
  }

  /// Handles the [OnboardingLoadCurrentStep] event.
  /// Determines the current step based on user data or defaults to the first step.
  void _onOnboardingLoadCurrentStep(
    OnboardingLoadCurrentStep event,
    Emitter<OnboardingState> emit,
  ) {
    // For simplicity, always start at step 0.
    // Could be enhanced to load saved progress if user quits mid-onboarding.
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
      // Refresh the user model in AuthBloc as profile has changed
      final updatedUserModel = await _authRepository.fetchUserProfile(userId);
      _authBloc.add(AuthUserProfileUpdated(updatedUserModel));

      emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 1));
    } catch (e) {
      print('OnboardingBloc._onOnboardingProfileDetailsSubmitted Exception: ${e.toString()}');
      emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      // Keep user on the same step to correct errors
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
        emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 1)); // Stay on consents
        return;
      }

      if (event.privacyPolicyAccepted) {
        await _authRepository.acceptPrivacyPolicy();
      } else {
        emit(state.copyWith(status: OnboardingStatus.error, errorMessage: 'Privacy Policy must be accepted.'));
        emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 1)); // Stay on consents
        return;
      }
      
      // Update marketing consent in user_settings
      // Assuming 'email_newsletter_general' is the key for general marketing consent
      await _authRepository.updateUserSettings(userId, {
        'email_newsletter_general': event.marketingConsent,
        // Add other consent-related settings here if they are in user_settings
        // For example, if 'data_processing_for_personalization' was a checkbox:
        // 'data_processing_for_personalization': event.personalizationConsent, (would need to add to event)
      });
      
      // Refresh the user model in AuthBloc as profile (terms_accepted_at) has changed
      final updatedUserModel = await _authRepository.fetchUserProfile(userId);
      _authBloc.add(AuthUserProfileUpdated(updatedUserModel));

      emit(state.copyWith(status: OnboardingStatus.preferences, currentStep: 2));
    } catch (e) {
      print('OnboardingBloc._onOnboardingConsentsSubmitted Exception: ${e.toString()}');
      emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      emit(state.copyWith(status: OnboardingStatus.consents, currentStep: 1)); // Stay on consents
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

      // Update profile for homeCity
      if (event.homeCity != null && event.homeCity!.isNotEmpty) {
        await _authRepository.updateUserProfile(userId: userId, homeCity: event.homeCity);
      }

      // Update user_settings for language and themeMode
      final settingsToUpdate = <String, dynamic>{};
      if (event.language != null) {
        settingsToUpdate['preferred_language'] = event.language;
      }
      if (event.themeMode != null) {
        settingsToUpdate['preferred_color_mode'] = event.themeMode;
      }
      // Add other preference settings here from user_settings table
      // e.g. 'email_events_in_home_city': true/false based on a checkbox

      if (settingsToUpdate.isNotEmpty) {
        await _authRepository.updateUserSettings(userId, settingsToUpdate);
      }
      
      await _authRepository.setOnboardingCompleted(userId);

      // Crucially, inform AuthBloc that user profile (onboarding_completed) has been updated.
      // AuthBloc will then re-fetch the profile and emit AuthState.authenticated if onboarding is complete.
      final updatedUserModel = await _authRepository.fetchUserProfile(userId);
      _authBloc.add(AuthUserProfileUpdated(updatedUserModel));
      
      // This signals the OnboardingBloc itself has finished its job.
      // The AuthBloc and GoRouter redirect logic will handle navigation away from onboarding.
      emit(state.copyWith(status: OnboardingStatus.complete, currentStep: 3));

    } catch (e) {
      print('OnboardingBloc._onOnboardingPreferencesSubmitted Exception: ${e.toString()}');
      emit(state.copyWith(status: OnboardingStatus.error, errorMessage: e.toString()));
      emit(state.copyWith(status: OnboardingStatus.preferences, currentStep: 2)); // Stay on preferences
    }
  }

  /// Handles the [OnboardingStepCompleted] event.
  /// Moves the onboarding process to the next step or completes it.
  void _onOnboardingStepCompleted(
    OnboardingStepCompleted event,
    Emitter<OnboardingState> emit,
  ) {
    // This event might be used if steps are completed by some other means
    // or for more granular tracking. For now, primary transitions are in submit handlers.
    final nextStep = event.completedStep + 1;
    OnboardingStatus nextStatus;
    if (nextStep == 1) nextStatus = OnboardingStatus.consents;
    else if (nextStep == 2) nextStatus = OnboardingStatus.preferences;
    else if (nextStep >=3) nextStatus = OnboardingStatus.complete;
    else nextStatus = OnboardingStatus.profileDetails; // default or error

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
} 