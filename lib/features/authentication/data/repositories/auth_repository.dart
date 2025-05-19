import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';

/// Abstract repository for authentication functionalities.
abstract class AuthRepository {
  /// Stream of [User] changes from Supabase.
  Stream<User?> get authStateChanges;

  /// Gets the current Supabase [User].
  User? get currentUser;

  /// Gets the current application [UserModel].
  /// This might involve fetching profile data after authentication.
  Future<UserModel> get user;

  /// Signs up a new user with email and password.
  /// 
  /// Returns the [User] if successful, otherwise throws an exception.
  Future<User?> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  });

  /// Signs in a user with email and password.
  /// 
  /// Throws an exception on failure.
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  /// Verifies OTP for email signup.
  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpVerificationType type,
  });

  /// Resends an OTP for a given email and type.
  /// 
  /// Typically used for flows like email confirmation or phone verification.
  Future<void> resendOtp({required String email, required OtpVerificationType type});

  /// Signs in a user with Google.
  /// 
  /// Throws an exception on failure.
  Future<void> signInWithGoogle();

  /// Signs out the current user.
  Future<void> signOut();

  /// Sends a password reset email.
  Future<void> sendPasswordResetEmail(String email);

  /// Updates the user's password. Requires the user to be authenticated.
  Future<void> updateUserPassword(String newPassword);

  /// Fetches the user profile from the 'profiles' table.
  Future<UserModel> fetchUserProfile(String userId);

  /// Updates the user's profile data in the 'profiles' table.
  Future<void> updateUserProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String? homeCity,
    String? homeCountryCode,
    String? phoneNumber,
    DateTime? dateOfBirth,
  });

  /// Updates user settings in the 'user_settings' table.
  Future<void> updateUserSettings(String userId, Map<String, dynamic> settings);

  /// Updates user preferences in the 'user_preferences' table.
  Future<void> updateUserPreferences({String? language, String? themeMode, String? homeCity, List<String>? interests});

  /// Accepts the terms and conditions.
  Future<void> acceptTerms();

  /// Accepts the privacy policy.
  Future<void> acceptPrivacyPolicy();

  /// Sets the onboarding completion status.
  Future<void> setOnboardingCompleted(String userId);
}

/// Defines the types of OTP verification processes.
/// This aligns with Supabase's `one_time_token_type` where applicable.
enum OtpVerificationType {
  /// Corresponds to Supabase 'confirmation_token'. Used for verifying email after signup.
  emailConfirmation,

  /// Corresponds to Supabase 'recovery_token'. Used when a user has forgotten their password.
  passwordRecovery,

  /// Corresponds to Supabase 'email_change_token_new' or 'email_change_token_current'.
  /// Used when a user is changing their email address.
  emailChange,

  /// Corresponds to Supabase 'phone_change_token'. Used when a user is changing their phone number.
  phoneChange,

  /// Corresponds to Supabase 'reauthentication_token'. Used for verifying a user's identity for sensitive actions.
  reauthentication,
  
  // If Supabase introduces other OTP types like generic SMS for 2FA, they can be added here.
  // For now, these cover the main one-time token types.
}