/// Placeholder for SettingsBloc
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'settings_event.dart';
// import 'settings_state.dart';

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';
import 'package:eventshop_cursor/features/user_profile/data/repositories/user_profile_repository.dart';
import 'package:eventshop_cursor/core/error_handling/failure.dart';
import './settings_event.dart';
import './settings_state.dart';

// Import a ThemeService or similar if settings like color mode need to interact with it.
// import 'package:eventshop_cursor/core/theme/theme_service.dart'; 

/// BLoC responsible for managing the user's application settings.
/// Interacts with [UserProfileRepository] to persist settings and can also
/// coordinate with other services (e.g., ThemeService) for immediate application of settings.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final UserProfileRepository _userProfileRepository;
  // final ThemeService? _themeService; // Optional: for theme changes

  SettingsBloc({
    required UserProfileRepository userProfileRepository,
    // ThemeService? themeService, // Optional
  })
      : _userProfileRepository = userProfileRepository,
        // _themeService = themeService,
        super(SettingsInitial()) {
    on<LoadUserSettings>(_onLoadUserSettings);
    on<UpdateUserSettingsRequested>(_onUpdateUserSettingsRequested);
    on<ClearSettings>(_onClearSettings);
  }

  /// Handles the [LoadUserSettings] event.
  /// Fetches user settings and emits [SettingsLoaded] or [SettingsError].
  Future<void> _onLoadUserSettings(
    LoadUserSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsLoading());
    try {
      final settings = await _userProfileRepository.getUserSettings(event.userId);
      // Optionally apply settings like theme mode here if a ThemeService is used
      // _themeService?.applyColorMode(settings.preferredColorMode);
      emit(SettingsLoaded(settings));
    } on Failure catch (e) {
      emit(SettingsError(e.message));
    } catch (e) {
      emit(SettingsError('An unexpected error occurred while loading settings: ${e.toString()}'));
    }
  }

  /// Handles the [UpdateUserSettingsRequested] event.
  /// Provides optimistic UI update by emitting [SettingsUpdateInProgress] with new settings,
  /// then attempts to persist changes via repository.
  /// Emits [SettingsUpdateSuccess] or [SettingsError].
  Future<void> _onUpdateUserSettingsRequested(
    UpdateUserSettingsRequested event,
    Emitter<SettingsState> emit,
  ) async {
    // Optimistic UI update: emit the new settings in a progress state.
    // The UI can react to this immediately.
    emit(SettingsUpdateInProgress(optimisticSettings: event.updatedSettings));

    // Optionally apply settings like theme mode here if a ThemeService is used
    // _themeService?.applyColorMode(event.updatedSettings.preferredColorMode);

    try {
      await _userProfileRepository.updateUserSettings(event.updatedSettings);
      emit(SettingsUpdateSuccess(event.updatedSettings));
    } on Failure catch (e) {
      emit(SettingsError(e.message));
      // Optional: Revert to a previous loaded state if the optimistic update should be rolled back.
      // This depends on the desired UX. For settings, often allowing the optimistic UI
      // to persist and showing an error is acceptable, prompting user to retry.
      // If rollback is needed, you might need to hold onto the 'last known good state'.
      // For now, we just show the error and the UI reflects the optimistic state.
      // if (state is SettingsUpdateInProgress && (state as SettingsUpdateInProgress).previousSettings != null) {
      //   emit(SettingsLoaded((state as SettingsUpdateInProgress).previousSettings!));
      // }
    } catch (e) {
      emit(SettingsError('An unexpected error occurred while updating settings: ${e.toString()}'));
    }
  }

  /// Handles the [ClearSettings] event.
  /// Emits [SettingsInitial] to clear out any existing settings data.
  Future<void> _onClearSettings(
    ClearSettings event,
    Emitter<SettingsState> emit,
  ) async {
    emit(SettingsInitial());
  }
} 