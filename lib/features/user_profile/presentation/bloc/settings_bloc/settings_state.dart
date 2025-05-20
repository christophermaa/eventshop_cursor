import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';

/// Base class for all states related to user settings.
abstract class SettingsState extends Equatable {
  final UserSettingsModel? userSettings;

  const SettingsState({this.userSettings});

  @override
  List<Object?> get props => [userSettings];
}

/// The initial state of the user settings area.
class SettingsInitial extends SettingsState {
  SettingsInitial() : super(userSettings: null);
}

/// State indicating that user settings are currently being loaded.
class SettingsLoading extends SettingsState {
  SettingsLoading({UserSettingsModel? previousSettings}) 
      : super(userSettings: previousSettings);
}

/// State indicating that user settings have been successfully loaded.
/// Contains the loaded [settings] information.
class SettingsLoaded extends SettingsState {
  const SettingsLoaded(UserSettingsModel settings) : super(userSettings: settings);
}

/// State indicating that an update to user settings is in progress.
/// May carry the [optimisticSettings] for immediate UI feedback before server confirmation.
class SettingsUpdateInProgress extends SettingsState {
  const SettingsUpdateInProgress({UserSettingsModel? optimisticSettings}) 
      : super(userSettings: optimisticSettings);
}

/// State indicating that user settings have been successfully updated.
/// Contains the [updatedSettings] model.
class SettingsUpdateSuccess extends SettingsState {
  const SettingsUpdateSuccess(UserSettingsModel updatedSettings) 
      : super(userSettings: updatedSettings);
}

/// State indicating that an error occurred while fetching or updating user settings.
/// Contains an error [message].
class SettingsError extends SettingsState {
  final String message;
  const SettingsError(this.message, {UserSettingsModel? previousSettings}) 
      : super(userSettings: previousSettings);

  @override
  List<Object?> get props => [message, userSettings];
} 