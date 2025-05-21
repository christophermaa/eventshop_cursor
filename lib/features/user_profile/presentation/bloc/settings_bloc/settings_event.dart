import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';

/// Base class for all events related to user settings.
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger loading the user's settings.
/// Requires the [userId] (which is the profileId for user_settings table).
class LoadUserSettings extends SettingsEvent {
  final String userId;

  const LoadUserSettings(this.userId);

  @override
  List<Object?> get props => [userId];
}

/// Event to trigger an update to the user's settings.
/// Contains the [updatedSettings] model with the new values.
class UpdateUserSettingsRequested extends SettingsEvent {
  final UserSettingsModel updatedSettings;

  const UpdateUserSettingsRequested(this.updatedSettings);

  @override
  List<Object?> get props => [updatedSettings];
}

/// Event to clear settings data, typically on logout.
class ClearSettings extends SettingsEvent {}

/// Event to trigger loading initial settings from local storage.
class LoadInitialSettings extends SettingsEvent {}

// Future granular events can be added here if needed, for example:
// class UpdateNotificationPreference extends SettingsEvent {
//   final String preferenceKey;
//   final bool value;
//   const UpdateNotificationPreference(this.preferenceKey, this.value);
//   @override List<Object?> get props => [preferenceKey, value];
// }
// class UpdateDisplayPreference extends SettingsEvent { ... } 