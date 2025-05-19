import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import './auth_repository.dart';
import '../../../../core/error_handling/app_exception.dart';
import 'package:flutter/foundation.dart';

class AuthRepositoryImpl implements AuthRepository {
  final SupabaseClient _supabaseClient;

  AuthRepositoryImpl(this._supabaseClient);

  @override
  Stream<User?> get authStateChanges => _supabaseClient.auth.onAuthStateChange.map((authState) => authState.session?.user);

  @override
  User? get currentUser => _supabaseClient.auth.currentUser;

  @override
  Future<UserModel> get user async {
    if (currentUser == null) return UserModel.empty;
    try {
      return await fetchUserProfile(currentUser!.id);
    } catch (e) {
      print('AuthRepositoryImpl.user getter Exception: ${e.toString()}');
      return UserModel(id: currentUser!.id, email: currentUser!.email);
    }
  }

  @override
  Future<User?> signUp({required String email, required String password, Map<String, dynamic>? data}) async {
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        data: data, 
      );
      return response.user;
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.signUp AuthException: ${e.message}');
      throw AuthenticationException(e.message, s);
    } catch (e,s) {
      print('AuthRepositoryImpl.signUp Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred during sign up: ${e.toString()}', s);
    }
  }

  @override
  Future<void> signInWithEmailAndPassword({required String email, required String password}) async {
    try {
      await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.signInWithEmailAndPassword AuthException: ${e.message}');
      if (e.message.toLowerCase().contains('invalid login credentials')) {
        throw InvalidCredentialsException(e.message,s);
      }
      throw AuthenticationException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.signInWithEmailAndPassword Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred during sign in: ${e.toString()}',s);
    }
  }

  @override
  Future<void> verifyOtp({
    required String email,
    required String token,
    required OtpVerificationType type,
  }) async {
    try {
      await _supabaseClient.auth.verifyOTP(
        type: _mapOtpVerificationType(type),
        token: token,
        email: email,
      );
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.verifyOtp AuthException: ${e.message}');
      throw AuthenticationException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.verifyOtp Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred during OTP verification: ${e.toString()}',s);
    }
  }

  @override
  Future<void> resendOtp({required String email, required OtpVerificationType type}) async {
    final supabaseOtpType = _mapOtpVerificationType(type);
    if (supabaseOtpType == OtpType.signup || supabaseOtpType == OtpType.email || supabaseOtpType == OtpType.sms) {
      try {
        await _supabaseClient.auth.resend(type: supabaseOtpType, email: email);
      } on AuthException catch (e,s) {
        print('AuthRepositoryImpl.resendOtp AuthException (type: $type): ${e.message}');
        throw AuthenticationException(e.message,s);
      } catch (e,s) {
        print('AuthRepositoryImpl.resendOtp Exception (type: $type): ${e.toString()}');
        throw UnexpectedException('An unexpected error occurred while resending OTP: ${e.toString()}',s);
      }
    } else {
      print('AuthRepositoryImpl.resendOtp Warning: OTP resend for type $type ($supabaseOtpType) might not be supported directly.');
      throw ValidationException('OTP resend for type $type is not supported by this method.');
    }
  }

  OtpType _mapOtpVerificationType(OtpVerificationType type) {
    switch (type) {
      case OtpVerificationType.emailConfirmation:
        return OtpType.signup;
      case OtpVerificationType.passwordRecovery:
        return OtpType.recovery;
      case OtpVerificationType.emailChange:
        return OtpType.email; 
      case OtpVerificationType.phoneChange:
        return OtpType.sms;
      case OtpVerificationType.reauthentication:
        print("AuthRepositoryImpl._mapOtpVerificationType Warning: OtpVerificationType.reauthentication mapping to OtpType.email. Review if a different OtpType is needed.");
        return OtpType.email; 
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    try {
      await _supabaseClient.auth.signInWithOAuth(
        OAuthProvider.google,
      );
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.signInWithGoogle AuthException: ${e.message}');
      throw AuthenticationException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.signInWithGoogle Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred during Google Sign-In: ${e.toString()}',s);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.signOut AuthException: ${e.message}');
      throw AuthenticationException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.signOut Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred during sign out: ${e.toString()}',s);
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _supabaseClient.auth.resetPasswordForEmail(
        email,
        redirectTo: kIsWeb 
          ? '\${Uri.base.origin}/reset-password' 
          : 'io.eventshop.cursor://reset-password',
      );
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.sendPasswordResetEmail AuthException: ${e.message}');
      throw AuthenticationException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.sendPasswordResetEmail Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred sending password reset email: ${e.toString()}',s);
    }
  }

  @override
  Future<void> updateUserPassword(String newPassword) async {
    final currentUser = _supabaseClient.auth.currentUser;
    if (currentUser == null) {
      print('AuthRepositoryImpl.updateUserPassword Error: No authenticated user.');
      throw UnauthorizedException('No authenticated user to update password for.');
    }
    try {
      await _supabaseClient.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } on AuthException catch (e,s) {
      print('AuthRepositoryImpl.updateUserPassword AuthException: ${e.message}');
      throw AuthenticationException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.updateUserPassword Exception: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred updating user password: ${e.toString()}',s);
    }
  }
  
  @override
  Future<UserModel> fetchUserProfile(String userId) async {
    try {
      final response = await _supabaseClient
          .from('profiles')
          .select('email, first_name, last_name, avatar_url, onboarding_completed, phone_number, date_of_birth, home_city') 
          .eq('id', userId)
          .single();

      return UserModel.fromMap(response, userId);
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.fetchUserProfile PostgrestException for $userId: ${e.message}');
      final supabaseUser = _supabaseClient.auth.currentUser;
      if (supabaseUser != null && supabaseUser.id == userId && e.code == 'PGRST116') {
         print('AuthRepositoryImpl.fetchUserProfile: Profile not found for $userId, returning basic model from auth user.');
         return UserModel(id: userId, email: supabaseUser.email); 
      }
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.fetchUserProfile Exception for $userId: ${e.toString()}');
      final supabaseUser = _supabaseClient.auth.currentUser;
      if (supabaseUser != null && supabaseUser.id == userId) {
         print('AuthRepositoryImpl.fetchUserProfile: Generic error for $userId, returning basic model from auth user.');
         return UserModel(id: userId, email: supabaseUser.email); 
      }
      throw UnexpectedException('Failed to fetch user profile: ${e.toString()}',s);
    }
  }

  @override
  Future<void> updateUserProfile({
    required String userId,
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String? homeCity,
    String? homeCountryCode,
    String? phoneNumber,
    DateTime? dateOfBirth,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updated_at': DateTime.now().toIso8601String(),
      };
      if (firstName != null) updates['first_name'] = firstName;
      if (lastName != null) updates['last_name'] = lastName;
      if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
      if (homeCity != null) updates['home_city'] = homeCity;
      if (homeCountryCode != null) updates['home_country_code'] = homeCountryCode;
      if (phoneNumber != null) updates['phone_number'] = phoneNumber;
      if (dateOfBirth != null) updates['date_of_birth'] = dateOfBirth.toIso8601String().substring(0,10);

      if (updates.length > 1) { 
        await _supabaseClient.from('profiles').update(updates).eq('id', userId);
      } 
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.updateUserProfile PostgrestException: ${e.message}');
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.updateUserProfile Exception: ${e.toString()}');
      throw UnexpectedException('Error updating user profile: ${e.toString()}',s);
    }
  }

  @override
  Future<void> updateUserSettings(String userId, Map<String, dynamic> settings) async {
    final currentUser = _supabaseClient.auth.currentUser;
    if (currentUser == null || currentUser.id != userId) {
        print('AuthRepositoryImpl.updateUserSettings Error: User not authorized or not authenticated.');
        throw UnauthorizedException('User not authorized to update these settings.');
    }
    try {
      // Ensure 'updated_at' is always set for user_settings table as well
      final Map<String, dynamic> settingsWithTimestamp = Map.from(settings);
      settingsWithTimestamp['updated_at'] = DateTime.now().toIso8601String();

      await _supabaseClient
          .from('user_settings')
          .update(settingsWithTimestamp)
          .eq('profile_id', userId);
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.updateUserSettings PostgrestException: ${e.message}');
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.updateUserSettings Exception: ${e.toString()}');
      throw UnexpectedException('Error updating user settings: ${e.toString()}',s);
    }
  }

  @override
  Future<void> updateUserPreferences({
    String? language,
    String? themeMode,
    String? homeCity, // This is also in updateUserProfile
    List<String>? interests,
  }) async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) {
      throw UnauthorizedException('User not authenticated');
    }
    try {
      final updates = <String, dynamic>{};
      if (language != null) updates['preferred_language'] = language;
      if (themeMode != null) updates['preferred_theme_mode'] = themeMode;
      // homeCity is managed by updateUserProfile, if this is for user_settings, schema needs update.
      // if (homeCity != null) updates['home_city'] = homeCity; 
      if (interests != null) updates['preferred_interests'] = interests; // Assumes a 'preferred_interests' column

      if (updates.isNotEmpty) {
        updates['updated_at'] = DateTime.now().toIso8601String(); // Ensure updated_at for user_settings
        await _supabaseClient.from('user_settings').update(updates).eq('profile_id', userId);
      }
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.updateUserPreferences PostgrestException: ${e.message}');
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.updateUserPreferences Exception: ${e.toString()}');
      throw UnexpectedException('Error updating user preferences: ${e.toString()}',s);
    }
  }

  @override
  Future<void> acceptTerms() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) throw UnauthorizedException('User not authenticated');
    try {
      await _supabaseClient.from('profiles').update({
        'terms_accepted_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.acceptTerms PostgrestException: ${e.message}');
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.acceptTerms Exception: ${e.toString()}');
      throw UnexpectedException('Error accepting terms: ${e.toString()}',s);
    }
  }

  @override
  Future<void> acceptPrivacyPolicy() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) throw UnauthorizedException('User not authenticated');
    try {
      await _supabaseClient.from('profiles').update({
        'privacy_policy_accepted_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.acceptPrivacyPolicy PostgrestException: ${e.message}');
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.acceptPrivacyPolicy Exception: ${e.toString()}');
      throw UnexpectedException('Error accepting privacy policy: ${e.toString()}',s);
    }
  }

  @override
  Future<void> setOnboardingCompleted(String userId) async {
    if (userId.isEmpty) {
       print('AuthRepositoryImpl.setOnboardingCompleted Error: userId is empty.');
      throw ValidationException('User ID cannot be empty to set onboarding completed.');
    }
    try {
      await _supabaseClient.from('profiles').update({
        'onboarding_completed': true,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', userId);
      print('AuthRepositoryImpl.setOnboardingCompleted: Profile onboarding_completed set to true for $userId');
    } on PostgrestException catch (e,s) {
      print('AuthRepositoryImpl.setOnboardingCompleted PostgrestException for $userId: ${e.message}');
      throw DatabaseException(e.message,s);
    } catch (e,s) {
      print('AuthRepositoryImpl.setOnboardingCompleted Exception for $userId: ${e.toString()}');
      throw UnexpectedException('Error setting onboarding completed status: ${e.toString()}',s);
    }
  }
} 