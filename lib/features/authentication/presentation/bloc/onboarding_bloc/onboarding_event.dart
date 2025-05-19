part of 'onboarding_bloc.dart';

abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();
  @override
  List<Object?> get props => [];
}

/// Event to signal the BLoC to load or determine the current onboarding step.
class OnboardingLoadCurrentStep extends OnboardingEvent {
  const OnboardingLoadCurrentStep();
}

/// Event triggered when profile details are submitted.
class OnboardingProfileDetailsSubmitted extends OnboardingEvent {
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final DateTime? dateOfBirth;

  const OnboardingProfileDetailsSubmitted({
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    this.dateOfBirth,
  });

  @override
  List<Object?> get props => [firstName, lastName, phoneNumber, dateOfBirth];
}

/// Event triggered when consent choices are submitted.
class OnboardingConsentsSubmitted extends OnboardingEvent {
  final bool termsAccepted;
  final bool privacyPolicyAccepted;
  final bool marketingConsent; // Example, adjust as per your user_settings table

  const OnboardingConsentsSubmitted({
    required this.termsAccepted,
    required this.privacyPolicyAccepted,
    required this.marketingConsent,
  });

  @override
  List<Object?> get props => [termsAccepted, privacyPolicyAccepted, marketingConsent];
}

/// Event triggered when user preferences are submitted.
class OnboardingPreferencesSubmitted extends OnboardingEvent {
  final String? language;
  final String? themeMode;
  final String? homeCity;
  final String? countryCode;
  // final List<String>? interests; // Example

  const OnboardingPreferencesSubmitted({
    this.language,
    this.themeMode,
    this.homeCity,
    this.countryCode,
    // this.interests,
  });

  @override
  List<Object?> get props => [language, themeMode, homeCity, countryCode, /*interests*/];
}

/// Event to indicate a specific onboarding step has been successfully processed.
class OnboardingStepCompleted extends OnboardingEvent {
  final int completedStep; // e.g., 0 for profile, 1 for consents

  const OnboardingStepCompleted({required this.completedStep});

  @override
  List<Object> get props => [completedStep];
}

/// Event to indicate the user chose to skip (or partially skip) the onboarding flow.
class OnboardingSkipped extends OnboardingEvent {
  const OnboardingSkipped();
}

// This can be removed if errors are handled primarily through BLoC states.
// class OnboardingErrorOccurred extends OnboardingEvent {
//   final String errorMessage;
//   const OnboardingErrorOccurred(this.errorMessage);
//   @override
//   List<Object> get props => [errorMessage];
// }

// Profile Details Events
class OnboardingFirstNameChanged extends OnboardingEvent {
  final String firstName;
  const OnboardingFirstNameChanged(this.firstName);
  @override
  List<Object> get props => [firstName];
}

class OnboardingLastNameChanged extends OnboardingEvent {
  final String lastName;
  const OnboardingLastNameChanged(this.lastName);
  @override
  List<Object> get props => [lastName];
}

class OnboardingPhoneNumberChanged extends OnboardingEvent {
  final String phoneNumber;
  const OnboardingPhoneNumberChanged(this.phoneNumber);
  @override
  List<Object> get props => [phoneNumber];
}

class OnboardingDateOfBirthChanged extends OnboardingEvent {
  final DateTime? dateOfBirth;
  const OnboardingDateOfBirthChanged(this.dateOfBirth);
  @override
  List<Object?> get props => [dateOfBirth];
}

// Consents Events
class OnboardingTermsAcceptedChanged extends OnboardingEvent {
  final bool accepted;
  const OnboardingTermsAcceptedChanged(this.accepted);
  @override
  List<Object> get props => [accepted];
}

class OnboardingPrivacyPolicyAcceptedChanged extends OnboardingEvent {
  final bool accepted;
  const OnboardingPrivacyPolicyAcceptedChanged(this.accepted);
  @override
  List<Object> get props => [accepted];
}

// Preferences Events (simplified for brevity, add all as needed)
class OnboardingLanguageChanged extends OnboardingEvent {
  final String language;
  const OnboardingLanguageChanged(this.language);
  @override
  List<Object> get props => [language];
}

class OnboardingColorModeChanged extends OnboardingEvent {
  final String colorMode; // e.g., 'light', 'dark', 'system'
  const OnboardingColorModeChanged(this.colorMode);
  @override
  List<Object> get props => [colorMode];
}

// Example for a boolean preference
class OnboardingEmailMarketingChanged extends OnboardingEvent {
  final bool allow;
  const OnboardingEmailMarketingChanged(this.allow);
   @override
  List<Object> get props => [allow];
}

/// Event to signal the BLoC to navigate to the previous onboarding step.
class OnboardingPreviousStepRequested extends OnboardingEvent {
  const OnboardingPreviousStepRequested();
}

// --- Events for live data updates in OnboardingState ---

/// Event to update profile details in BLoC state as user types/selects.
class OnboardingProfileDataChanged extends OnboardingEvent {
  final String? firstName;
  final String? lastName;
  final String? phoneNumber; // Storing as raw string, validation happens on submit
  final DateTime? dateOfBirth;

  const OnboardingProfileDataChanged({
    this.firstName,
    this.lastName,
    this.phoneNumber,
    this.dateOfBirth,
  });

  @override
  List<Object?> get props => [firstName, lastName, phoneNumber, dateOfBirth];
}

/// Event to update preferences data in BLoC state as user selects.
class OnboardingPreferencesDataChanged extends OnboardingEvent {
  final String? language;
  final String? themeMode;
  final String? countryCode;

  const OnboardingPreferencesDataChanged({
    this.language,
    this.themeMode,
    this.countryCode,
  });

  @override
  List<Object?> get props => [language, themeMode, countryCode];
}

/// Event to update consent choices in BLoC state as user toggles.
class OnboardingConsentsDataChanged extends OnboardingEvent {
  final bool? termsAccepted;
  final bool? privacyPolicyAccepted;
  final bool? marketingConsent;

  const OnboardingConsentsDataChanged({
    this.termsAccepted,
    this.privacyPolicyAccepted,
    this.marketingConsent,
  });

  @override
  List<Object?> get props => [termsAccepted, privacyPolicyAccepted, marketingConsent];
} 