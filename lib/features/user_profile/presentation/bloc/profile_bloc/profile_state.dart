import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';

/// Base class for all states related to the user's profile.
abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

/// The initial state of the profile feature area.
class ProfileInitial extends ProfileState {}

/// State indicating that profile data is currently being loaded.
class ProfileLoading extends ProfileState {}

/// State indicating that profile data has been successfully loaded.
/// Contains the loaded [profile] information.
class ProfileLoaded extends ProfileState {
  final ProfileModel profile;

  const ProfileLoaded(this.profile);

  @override
  List<Object?> get props => [profile];
}

/// State indicating that an update to the profile (info or avatar) is in progress.
class ProfileUpdateInProgress extends ProfileState {
  final ProfileModel? currentProfile; // Optionally carry current profile for optimistic updates
  const ProfileUpdateInProgress({this.currentProfile});

   @override
  List<Object?> get props => [currentProfile];
}

/// State indicating that the profile has been successfully updated.
/// Contains the [updatedProfile] model.
class ProfileUpdateSuccess extends ProfileState {
  final ProfileModel updatedProfile;

  const ProfileUpdateSuccess(this.updatedProfile);

  @override
  List<Object?> get props => [updatedProfile];
}

/// State indicating that an error occurred while fetching or updating profile data.
/// Contains an error [message].
class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);

  @override
  List<Object?> get props => [message];
} 