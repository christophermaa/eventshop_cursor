/// Placeholder for UserProfileRepository interface and implementation

// abstract class UserProfileRepository {}

// class UserProfileRepositoryImpl implements UserProfileRepository {} 

import 'dart:io';
import 'dart:typed_data'; // Added for Uint8List
import 'package:flutter/foundation.dart'; // Added for kIsWeb
import 'package:http/http.dart' as http; // Added for http requests
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart'; // Changed from failure.dart
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';

/// Abstract interface for user profile and settings data operations.
abstract class UserProfileRepository {
  Future<ProfileModel> getProfile(String userId);
  Future<void> updateProfile(ProfileModel profile);
  Future<String?> uploadAvatar(String userId, File imageFile, String? oldAvatarUrl);
  Future<UserSettingsModel> getUserSettings(String userId);
  Future<void> updateUserSettings(UserSettingsModel settings);
  Future<void> deleteUserProfile(String userId);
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
    } on PostgrestException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase error getting profile: ${e.message}');
      throw DatabaseException('Failed to load profile: ${e.message}', s); // Use DatabaseException
    } catch (e, s) {
      print('UserProfileRepositoryImpl: Generic error getting profile: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred while getting profile: ${e.toString()}', s); // Use UnexpectedException
    }
  }

  @override
  Future<void> updateProfile(ProfileModel profile) async {
    try {
      final data = profile.toJson();
      if (data.containsKey('id')) {
        data.remove('id'); 
      }
      data['updated_at'] = DateTime.now().toIso8601String();

      await _supabaseClient
          .from('profiles')
          .update(data)
          .eq('id', profile.id);
    } on PostgrestException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase error updating profile: ${e.message}');
      throw DatabaseException('Failed to update profile: ${e.message}', s); // Use DatabaseException
    } catch (e, s) {
      print('UserProfileRepositoryImpl: Generic error updating profile: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred while updating profile: ${e.toString()}', s); // Use UnexpectedException
    }
  }
  
  @override
  Future<String?> uploadAvatar(String userId, File imageFile, String? oldAvatarPath) async {
    try {
      final fileExt = imageFile.path.split('.').last.toLowerCase();
      final fileName = 'avatar.$fileExt'; 
      final filePath = '$userId/$fileName'; 
      const String avatarBucket = 'user-assets'; 

      if (oldAvatarPath != null && oldAvatarPath.isNotEmpty) {
        try {
            final uri = Uri.parse(oldAvatarPath);
            final pathParts = uri.pathSegments;
            int bucketNameIndex = pathParts.indexOf(avatarBucket);
            if (bucketNameIndex != -1 && pathParts.length > bucketNameIndex + 1) {
                final oldStoragePath = pathParts.sublist(bucketNameIndex + 1).join('/');
                if (oldStoragePath.isNotEmpty && oldStoragePath != filePath) { 
                    await _supabaseClient.storage.from(avatarBucket).remove([oldStoragePath]);
                    print('UserProfileRepositoryImpl: Successfully removed old avatar: $oldStoragePath');
                }
            } else {
                 print('UserProfileRepositoryImpl: Could not parse old avatar path for deletion: $oldAvatarPath. Path segments: $pathParts, Bucket index: $bucketNameIndex');
            }
        } catch (e) {
          print('UserProfileRepositoryImpl: Failed to remove old avatar ($oldAvatarPath), proceeding with upload. Error: $e');
        }
      }

      String publicUrl;
      if (kIsWeb) {
        final response = await http.get(Uri.parse(imageFile.path));
        if (response.statusCode == 200) {
          final Uint8List fileBytes = response.bodyBytes;
          await _supabaseClient.storage
              .from(avatarBucket)
              .uploadBinary(
                filePath, 
                fileBytes,
                fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
              );
          publicUrl = _supabaseClient.storage
              .from(avatarBucket)
              .getPublicUrl(filePath);
        } else {
          throw NetworkException('Failed to fetch image for web upload. Status: ${response.statusCode}'); // Use NetworkException
        }
      } else {
        await _supabaseClient.storage
            .from(avatarBucket)
            .upload(
              filePath, 
              imageFile,
              fileOptions: const FileOptions(cacheControl: '3600', upsert: true), 
            );
        publicUrl = _supabaseClient.storage
            .from(avatarBucket)
            .getPublicUrl(filePath);
      }
      
      await _supabaseClient.from('profiles').update({
        'avatar_url': publicUrl,
        'updated_at': DateTime.now().toIso8601String()
      }).eq('id', userId);

      return publicUrl;
    } on StorageException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase storage error uploading avatar: ${e.message}');
      // StorageException can be considered a type of Network/Server issue or a specific Database/Storage issue.
      // Using a generic NetworkException or a custom Storage AppException if defined.
      // For now, let's use NetworkException as it often relates to connectivity with the storage service.
      throw NetworkException('Failed to upload avatar: ${e.message}', s); 
    } on PostgrestException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase DB error updating avatar_url: ${e.message}');
      throw DatabaseException('Failed to update profile with new avatar: ${e.message}', s); // Use DatabaseException
    } catch (e, s) {
      print('UserProfileRepositoryImpl: Generic error uploading avatar: ${e.toString()}');
      throw UnexpectedException('An unexpected avatar upload error: ${e.toString()}', s); // Use UnexpectedException
    }
  }

  @override
  Future<UserSettingsModel> getUserSettings(String userId) async {
    try {
      final response = await _supabaseClient
          .from('user_settings')
          .select()
          .eq('profile_id', userId)
          .maybeSingle(); 

      if (response == null) {
        print('UserProfileRepositoryImpl: No user settings found for $userId, returning default.');
        return UserSettingsModel(profileId: userId); 
      }
      return UserSettingsModel.fromJson(response);
    } on PostgrestException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase error getting user settings: ${e.message}');
      throw DatabaseException('Failed to load user settings: ${e.message}', s); // Use DatabaseException
    } catch (e, s) {
      print('UserProfileRepositoryImpl: Generic error getting user settings: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred while getting user settings: ${e.toString()}', s); // Use UnexpectedException
    }
  }

  @override
  Future<void> updateUserSettings(UserSettingsModel settings) async {
    try {
      final updateData = settings.toJson();
      updateData.remove('profile_id'); 
      
      if (updateData.isEmpty) {
        print("UserProfileRepositoryImpl: No actual changes to update in UserSettings after toJson filtering.");
        return;
      }
      updateData['updated_at'] = DateTime.now().toIso8601String();

      await _supabaseClient
          .from('user_settings')
          .update(updateData) 
          .eq('profile_id', settings.profileId);
    } on PostgrestException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase error updating user settings: ${e.message}');
      throw DatabaseException('Failed to update user settings: ${e.message}', s); // Use DatabaseException
    } catch (e, s) {
      print('UserProfileRepositoryImpl: Generic error updating user settings: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred while updating user settings: ${e.toString()}', s); // Use UnexpectedException
    }
  }

  @override
  Future<void> deleteUserProfile(String userId) async {
    try {
      await _supabaseClient
          .from('profiles')
          .update({
            'deletion_requested_at': DateTime.now().toIso8601String(),
            // 'status': 'deletion_requested' // Assuming 'status' field and value exist; verify schema.
            // If you have an EntityStatus enum and it's used in profiles:
            // 'status': EntityStatus.deletionRequested.toJson(), // Or similar if EntityStatus has toJson() for DB values
            // For now, commenting out status update if it's not confirmed in profiles schema
            // and `app_exception.dart` doesn't provide EntityStatus.
          }) 
          .eq('id', userId);
      print('UserProfileRepositoryImpl: Marked profile for deletion for user $userId.');
    } on PostgrestException catch (e, s) { // Added stackTrace
      print('UserProfileRepositoryImpl: Supabase error marking profile for deletion: ${e.message}');
      throw DatabaseException('Failed to request profile deletion: ${e.message}', s); // Use DatabaseException
    } catch (e,s) {
      print('UserProfileRepositoryImpl: Generic error marking profile for deletion: ${e.toString()}');
      throw UnexpectedException('An unexpected error occurred while requesting profile deletion: ${e.toString()}', s); // Use UnexpectedException
    }
  }
} 