part of 'onboarding_bloc.dart';

// @immutable // Moved to onboarding_bloc.dart
// enum OnboardingStatus { ... } // Definition remains

// class OnboardingState extends Equatable { ... } // Definition remains
// No imports here

@immutable
enum OnboardingStatus {
  initial,
  profileDetails,
  consents,
  preferences,
  loading,
  error,
  complete
}

/// Base class for all onboarding states.
/// Ensures that states can be compared for equality.
class OnboardingState extends Equatable {
  final OnboardingStatus status;
  final int currentStep; // 0: profile, 1: consents, 2: preferences
  final String? errorMessage;
  final UserModel user; // Store user data relevant to onboarding

  // Form field values - consider if these are better managed in UI layer with FormKeys
  // For simplicity in BLoC state, only include if absolutely necessary for BLoC logic
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final bool termsAccepted;
  final bool privacyPolicyAccepted;
  final bool marketingConsent;
  final String? language;
  final String? themeMode;
  final String? homeCity;
  final String? homeCountryCode;

  const OnboardingState({
    this.status = OnboardingStatus.initial,
    this.currentStep = 0,
    this.errorMessage,
    this.user = UserModel.empty,
    this.firstName = '',
    this.lastName = '',
    this.phoneNumber,
    this.dateOfBirth,
    this.termsAccepted = false,
    this.privacyPolicyAccepted = false,
    this.marketingConsent = false, // Default based on your app's desired initial state
    this.language,
    this.themeMode,
    this.homeCity,
    this.homeCountryCode,
  });

  OnboardingState copyWith({
    OnboardingStatus? status,
    int? currentStep,
    String? errorMessage,
    UserModel? user,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    DateTime? dateOfBirth,
    bool? termsAccepted,
    bool? privacyPolicyAccepted,
    bool? marketingConsent,
    String? language,
    String? themeMode,
    String? homeCity,
    String? homeCountryCode,
    bool clearErrorMessage = false,
  }) {
    return OnboardingState(
      status: status ?? this.status,
      currentStep: currentStep ?? this.currentStep,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      user: user ?? this.user,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      termsAccepted: termsAccepted ?? this.termsAccepted,
      privacyPolicyAccepted: privacyPolicyAccepted ?? this.privacyPolicyAccepted,
      marketingConsent: marketingConsent ?? this.marketingConsent,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      homeCity: homeCity ?? this.homeCity,
      homeCountryCode: homeCountryCode ?? this.homeCountryCode,
    );
  }

  @override
  List<Object?> get props => [
        status,
        currentStep,
        errorMessage,
        user,
        firstName,
        lastName,
        phoneNumber,
        dateOfBirth,
        termsAccepted,
        privacyPolicyAccepted,
        marketingConsent,
        language,
        themeMode,
        homeCity,
        homeCountryCode,
      ];
}

/// The initial state of the onboarding process.
class OnboardingInitial extends OnboardingState {
  const OnboardingInitial();
}

/// State indicating that the onboarding process is in progress at a specific step.
class OnboardingInProgress extends OnboardingState {
  /// The current step of the onboarding process (e.g., 0 for profile details, 1 for consents, etc.).
  final int currentStep;

  const OnboardingInProgress({required this.currentStep});

  @override
  List<Object?> get props => [currentStep];
}

/// State indicating that an error occurred during the onboarding process.
class OnboardingFailure extends OnboardingState {
  final String message;

  const OnboardingFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

/// State indicating that the onboarding process has been successfully completed.
class OnboardingSuccess extends OnboardingState {
  const OnboardingSuccess();
}

/// State indicating that a specific step in the onboarding process is loading.
/// For example, when submitting profile details.
class OnboardingStepLoading extends OnboardingState {
  /// The step that is currently loading.
  final int loadingStep;
  const OnboardingStepLoading({required this.loadingStep});

  @override
  List<Object?> get props => [loadingStep];
} 