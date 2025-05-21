/// Placeholder for SettingsBloc
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'settings_event.dart';
// import 'settings_state.dart';

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';
import 'package:eventshop_cursor/features/user_profile/data/repositories/user_profile_repository.dart';
import 'package:eventshop_cursor/core/error_handling/failure.dart';
import 'package:eventshop_cursor/core/services/local_storage_service.dart';
import './settings_event.dart';
import './settings_state.dart';

// Import a ThemeService or similar if settings like color mode need to interact with it.
// import 'package:eventshop_cursor/core/theme/theme_service.dart'; 

/// BLoC responsible for managing the user's application settings.
/// Interacts with [UserProfileRepository] to persist settings and can also
/// coordinate with other services (e.g., ThemeService) for immediate application of settings.
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final UserProfileRepository _userProfileRepository;
  final LocalStorageService _localStorageService;

  SettingsBloc({
    required UserProfileRepository userProfileRepository,
    required LocalStorageService localStorageService,
  })
      : _userProfileRepository = userProfileRepository,
        _localStorageService = localStorageService,
        super(SettingsInitial()) {
    on<LoadUserSettings>(_onLoadUserSettings);
    on<UpdateUserSettingsRequested>(_onUpdateUserSettingsRequested);
    on<ClearSettings>(_onClearSettings);
    on<LoadInitialSettings>(_onLoadInitialSettings);

    add(LoadInitialSettings());
  }

  Future<void> _onLoadInitialSettings(
    LoadInitialSettings event,
    Emitter<SettingsState> emit,
  ) async {
    print("SettingsBloc: Handling LoadInitialSettings");
    try {
      final String? themeMode = await _localStorageService.getThemeMode();
      final String? languageCode = await _localStorageService.getLanguageCode();

      if (themeMode != null || languageCode != null) {
        // Create a UserSettingsModel using defaults and override with local values.
        // The profileId will be temporary here; actual user settings load will use the real one.
        UserSettingsModel initialSettings = const UserSettingsModel(profileId: 'local_temp_profile_id');

        if (themeMode != null) {
          initialSettings = initialSettings.copyWith(preferredColorMode: themeMode);
        }
        if (languageCode != null) {
          initialSettings = initialSettings.copyWith(preferredLanguage: languageCode);
        }

        emit(SettingsLoaded(initialSettings));
        print("SettingsBloc: Emitted SettingsLoaded from local storage - Theme: ${initialSettings.preferredColorMode}, Lang: ${initialSettings.preferredLanguage}");
      } else {
        print("SettingsBloc: No initial settings found in local storage.");
      }
    } catch (e) {
      print("SettingsBloc: Error loading initial settings from local storage: ${e.toString()}");
    }
  }

  /// Handles the [LoadUserSettings] event.
  /// Fetches user settings and emits [SettingsLoaded] or [SettingsError].
  Future<void> _onLoadUserSettings(
    LoadUserSettings event,
    Emitter<SettingsState> emit,
  ) async {
    print("SettingsBloc: Received LoadUserSettings for ${event.userId}");
    final UserSettingsModel? currentOptimisticSettings = (state is SettingsUpdateInProgress) ? state.userSettings : null;
    emit(SettingsLoading(previousSettings: currentOptimisticSettings ?? state.userSettings));
    print("SettingsBloc: Emitted SettingsLoading");
    try {
      final settingsFromSupabase = await _userProfileRepository.getUserSettings(event.userId);
      if (settingsFromSupabase.preferredColorMode != null) {
        await _localStorageService.setThemeMode(settingsFromSupabase.preferredColorMode!);
      }
      if (settingsFromSupabase.preferredLanguage != null) {
        await _localStorageService.setLanguageCode(settingsFromSupabase.preferredLanguage!);
      }
      emit(SettingsLoaded(settingsFromSupabase));
      print("SettingsBloc: Emitted SettingsLoaded from Supabase with ${settingsFromSupabase.preferredLanguage} and ${settingsFromSupabase.preferredColorMode}");
    } on Failure catch (e) {
      print("SettingsBloc: Failure loading settings from Supabase: ${e.message}");
      emit(SettingsError(e.message, previousSettings: state.userSettings));
    } catch (e) {
      print("SettingsBloc: Exception loading settings from Supabase: ${e.toString()}");
      emit(SettingsError('An unexpected error occurred while loading settings: ${e.toString()}', previousSettings: state.userSettings));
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
    print("SettingsBloc: Received UpdateUserSettingsRequested with ${event.updatedSettings.preferredLanguage} and ${event.updatedSettings.preferredColorMode}");
    final previousSettings = state.userSettings;
    emit(SettingsUpdateInProgress(optimisticSettings: event.updatedSettings));
    print("SettingsBloc: Emitted SettingsUpdateInProgress with ${event.updatedSettings.preferredLanguage} and ${event.updatedSettings.preferredColorMode}");
    try {
      await _userProfileRepository.updateUserSettings(event.updatedSettings);
      if (event.updatedSettings.preferredColorMode != null) {
        await _localStorageService.setThemeMode(event.updatedSettings.preferredColorMode!);
      }
      if (event.updatedSettings.preferredLanguage != null) {
        await _localStorageService.setLanguageCode(event.updatedSettings.preferredLanguage!);
      }
      emit(SettingsUpdateSuccess(event.updatedSettings));
      print("SettingsBloc: Emitted SettingsUpdateSuccess with ${event.updatedSettings.preferredLanguage} and ${event.updatedSettings.preferredColorMode}");
    } on Failure catch (e) {
      print("SettingsBloc: Failure updating settings: ${e.message}");
      emit(SettingsError(e.message, previousSettings: previousSettings));
    } catch (e) {
      print("SettingsBloc: Exception updating settings: ${e.toString()}");
      emit(SettingsError(
        'An unexpected error occurred while updating settings: ${e.toString()}',
        previousSettings: previousSettings,
      ));
    }
  }

  /// Handles the [ClearSettings] event.
  /// Emits [SettingsInitial] to clear out any existing settings data.
  Future<void> _onClearSettings(
    ClearSettings event,
    Emitter<SettingsState> emit,
  ) async {
    print("SettingsBloc: Clearing settings.");
    await _localStorageService.clearAllAppSettings();
    emit(SettingsInitial());
    print("SettingsBloc: Emitted SettingsInitial after clearing.");
  }
} 