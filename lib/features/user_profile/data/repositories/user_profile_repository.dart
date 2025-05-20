/// Placeholder for UserProfileRepository interface and implementation

// abstract class UserProfileRepository {}

// class UserProfileRepositoryImpl implements UserProfileRepository {} 

import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/core/error_handling/failure.dart'; // Assuming Failure class path
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';

/// Abstract interface for user profile and settings data operations.
abstract class UserProfileRepository {
  Future<ProfileModel> getProfile(String userId);
  Future<void> updateProfile(ProfileModel profile);
  Future<String?> uploadAvatar(String userId, File imageFile, String? oldAvatarUrl);
  Future<UserSettingsModel> getUserSettings(String userId);
  Future<void> updateUserSettings(UserSettingsModel settings);
}

/// Implementation of [UserProfileRepository] using Supabase.
class UserProfileRepositoryImpl implements UserProfileRepository {
  final SupabaseClient _supabaseClient;

  UserProfileRepositoryImpl(this._supabaseClient);

  @override
  Future<ProfileModel> getProfile(String userId) async {
    try {
      final response = await _supabaseClient
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return ProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      // Log e.message or e.details
      throw ServerFailure('Failed to load profile: ${e.message}');
    } catch (e) {
      throw ServerFailure('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<void> updateProfile(ProfileModel profile) async {
    try {
      await _supabaseClient
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to update profile: ${e.message}');
    } catch (e) {
      throw ServerFailure('An unexpected error occurred: ${e.toString()}');
    }
  }
  
  @override
  Future<String?> uploadAvatar(String userId, File imageFile, String? oldAvatarPath) async {
    try {
      final fileExt = imageFile.path.split('.').last;
      final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = '$userId/$fileName';

      // If an old avatar exists, attempt to remove it first.
      // Supabase storage doesn't directly support "update or insert new if old key doesn't exist",
      // and attempting to remove a non-existent file usually doesn't throw an error we need to catch here.
      if (oldAvatarPath != null && oldAvatarPath.isNotEmpty) {
        try {
          // Extract the path from the full URL if necessary
          // This assumes oldAvatarPath is the direct storage path, not the full URL.
          // If it's a full URL, you'll need to parse it to get the bucket path.
          final oldFileName = oldAvatarPath.split('/').last;
          if (oldFileName.isNotEmpty && oldFileName != fileName) { // don't delete if it's somehow the same file name
             await _supabaseClient.storage.from('avatars').remove(['$userId/$oldFileName']);
          }
        } catch (e) {
          // Log or handle minor error: Failed to remove old avatar, but proceed with upload
          print('Failed to remove old avatar: $e');
        }
      }

      await _supabaseClient.storage
          .from('avatars')
          .upload(filePath, imageFile);
      
      // Construct the public URL manually after successful upload.
      // The getPublicUrl method requires the path to the file within the bucket.
      final String publicUrl = _supabaseClient.storage
          .from('avatars')
          .getPublicUrl(filePath);

      return publicUrl;
    } on StorageException catch (e) {
      throw ServerFailure('Failed to upload avatar: ${e.message}');
    } catch (e) {
      throw ServerFailure('An unexpected avatar upload error: ${e.toString()}');
    }
  }

  @override
  Future<UserSettingsModel> getUserSettings(String userId) async {
    try {
      final response = await _supabaseClient
          .from('user_settings')
          .select()
          .eq('profile_id', userId)
          .single();
      return UserSettingsModel.fromJson(response);
    } on PostgrestException catch (e) {
      // If settings don't exist yet (e.g. trigger failed or new user before trigger),
      // it might throw a P<x_bin_475>002 (no rows found). Consider returning default or creating one.
      // For now, rethrow as server failure.
      throw ServerFailure('Failed to load user settings: ${e.message}');
    } catch (e) {
      throw ServerFailure('An unexpected error occurred: ${e.toString()}');
    }
  }

  @override
  Future<void> updateUserSettings(UserSettingsModel settings) async {
    try {
      await _supabaseClient
          .from('user_settings')
          .update(settings.toJson())
          .eq('profile_id', settings.profileId);
    } on PostgrestException catch (e) {
      throw ServerFailure('Failed to update user settings: ${e.message}');
    } catch (e) {
      throw ServerFailure('An unexpected error occurred: ${e.toString()}');
    }
  }
} 