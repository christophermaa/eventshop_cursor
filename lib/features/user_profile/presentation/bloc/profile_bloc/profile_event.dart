import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';

/// Base class for all events related to the user's profile.
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger loading the user's profile.
/// Requires the [userId] to fetch the specific profile.
class LoadProfile extends ProfileEvent {
  final String userId;

  const LoadProfile(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to trigger updating the user's profile information.
/// Contains the [updatedProfile] model with the new data.
class UpdateProfileInfo extends ProfileEvent {
  final ProfileModel updatedProfile;

  const UpdateProfileInfo(this.updatedProfile);

  @override
  List<Object?> get props => [updatedProfile];
}

/// Event to trigger updating the user's avatar.
/// Requires the [userId] and the [imageFile] to be uploaded.
/// Optionally takes [oldAvatarUrl] to facilitate deletion of the old avatar in storage.
class UpdateAvatar extends ProfileEvent {
  final String userId;
  final File imageFile;
  final String? oldAvatarUrl;

  const UpdateAvatar({required this.userId, required this.imageFile, this.oldAvatarUrl});

  @override
  List<Object?> get props => [userId, imageFile, oldAvatarUrl];
}

/// Event to clear profile data, typically on logout.
class ClearProfile extends ProfileEvent {} 