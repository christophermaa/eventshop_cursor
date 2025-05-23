import 'dart:async';
import 'dart:io'; // Required for File type in UpdateAvatar event if not already there
import 'package:bloc/bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';
import 'package:eventshop_cursor/features/user_profile/data/repositories/user_profile_repository.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart'; // Corrected import
import './profile_event.dart';
import './profile_state.dart';

/// BLoC responsible for managing the state of the user's profile.
/// It interacts with [UserProfileRepository] to fetch and update profile data.
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UserProfileRepository _userProfileRepository;

  ProfileBloc({required UserProfileRepository userProfileRepository})
      : _userProfileRepository = userProfileRepository,
        super(ProfileInitial()) {
    on<LoadProfile>(_onLoadProfile);
    on<UpdateProfileInfo>(_onUpdateProfileInfo);
    on<UpdateAvatar>(_onUpdateAvatar);
    on<ClearProfile>(_onClearProfile);
  }

  /// Handles the [LoadProfile] event.
  /// Fetches the user's profile and emits [ProfileLoaded] or [ProfileError].
  Future<void> _onLoadProfile(
    LoadProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());
    try {
      final profile = await _userProfileRepository.getProfile(event.userId);
      emit(ProfileLoaded(profile));
    } on AppException catch (e) { // Changed from Failure to AppException
      emit(ProfileError(e.toString())); // Use e.toString() for AppException
    } catch (e) {
      emit(ProfileError('An unexpected error occurred while loading the profile: ${e.toString()}'));
    }
  }

  /// Handles the [UpdateProfileInfo] event.
  /// Updates the profile information and emits [ProfileUpdateSuccess] or [ProfileError].
  Future<void> _onUpdateProfileInfo(
    UpdateProfileInfo event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    ProfileModel? currentProfileModel;
    if (currentState is ProfileLoaded) {
      currentProfileModel = currentState.profile;
    } else if (currentState is ProfileUpdateSuccess) { // If previous state was also a success
      currentProfileModel = currentState.updatedProfile;
    }
    // Emit progress state, potentially with current data for optimistic UI
    emit(ProfileUpdateInProgress(currentProfile: currentProfileModel)); 
    try {
      await _userProfileRepository.updateProfile(event.updatedProfile);
      emit(ProfileUpdateSuccess(event.updatedProfile));
    } on AppException catch (e) { // Changed from Failure to AppException
      emit(ProfileError(e.toString())); // Use e.toString() for AppException
      if (currentProfileModel != null) {
        emit(ProfileLoaded(currentProfileModel));
      }
    } catch (e) {
      emit(ProfileError('An unexpected error occurred while updating profile: ${e.toString()}'));
      if (currentProfileModel != null) {
        emit(ProfileLoaded(currentProfileModel));
      }
    }
  }

  /// Handles the [UpdateAvatar] event.
  /// Uploads a new avatar, updates the profile with the new avatar URL,
  /// and emits relevant states.
  Future<void> _onUpdateAvatar(
    UpdateAvatar event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;
    ProfileModel? currentProfileModel;

    if (currentState is ProfileLoaded) {
      currentProfileModel = currentState.profile;
    } else if (currentState is ProfileUpdateSuccess) {
      currentProfileModel = currentState.updatedProfile;
    } else if (currentState is ProfileUpdateInProgress && currentState.currentProfile != null){
      currentProfileModel = currentState.currentProfile;
    } else {
      // If there's no current profile data (e.g., initial state or error state),
      // it might be hard to proceed. Consider emitting an error or loading profile first.
      // For now, emit an error if no profile data is available to update avatar on.
      emit(const ProfileError('Cannot update avatar: Profile data not available.'));
      return;
    }

    emit(ProfileUpdateInProgress(currentProfile: currentProfileModel));

    try {
      final newAvatarUrl = await _userProfileRepository.uploadAvatar(
        event.userId,
        event.imageFile,
        event.oldAvatarUrl ?? currentProfileModel?.avatarUrl, // Pass current avatar URL as old one
      );

      if (newAvatarUrl != null && currentProfileModel != null) {
        final updatedProfile = currentProfileModel.copyWith(avatarUrl: newAvatarUrl);
        // After uploading avatar, call updateProfile to save the new URL to the database.
        await _userProfileRepository.updateProfile(updatedProfile);
        emit(ProfileUpdateSuccess(updatedProfile));
      } else if (newAvatarUrl == null) {
         // Use an appropriate AppException derivative
         throw NetworkException('Avatar upload returned null URL or failed silently.'); 
      }
    } on AppException catch (e) { // Changed from Failure to AppException
      emit(ProfileError(e.toString())); // Use e.toString() for AppException
      if (currentProfileModel != null) {
        emit(ProfileLoaded(currentProfileModel)); // Revert to previous loaded state on error
      }
    } catch (e) {
      emit(ProfileError('An unexpected error occurred while updating avatar: ${e.toString()}'));
      if (currentProfileModel != null) {
        emit(ProfileLoaded(currentProfileModel));
      }
    }
  }

  /// Handles the [ClearProfile] event.
  /// Emits [ProfileInitial] to clear out any existing profile data.
  Future<void> _onClearProfile(
    ClearProfile event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileInitial());
  }
} 