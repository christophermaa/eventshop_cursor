import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_state.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/notification_preferences_widget.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/setting_tile_widget.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/settings_group_widget.dart';
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart';
import 'package:eventshop_cursor/shared/widgets/buttons/primary_button.dart';
import 'package:eventshop_cursor/core/config/app_constants.dart';

/// Screen for managing user account settings.
///
/// Includes sections for general preferences, notifications, privacy, and accessibility.
/// Interacts with [SettingsBloc] to load and persist settings.
class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthBloc>().state;
    if (authState.status == AuthStatus.authenticated && authState.user.id.isNotEmpty) {
      _currentUserId = authState.user.id;
      context.read<SettingsBloc>().add(LoadUserSettings(_currentUserId!));
    } else {
       print("AccountSettingsScreen: User not authenticated or ID not available.");
    }
  }

  // Helper to build a switch tile for boolean settings
  Widget _buildSwitchTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return SettingTileWidget(
      title: title,
      subtitle: subtitle,
      trailingWidget: Switch(
        value: value,
        onChanged: enabled ? onChanged : null,
        activeColor: Theme.of(context).colorScheme.primary,
      ),
      onTap: enabled ? () => onChanged(!value) : null,
      enabled: enabled,
    );
  }

  // Helper to build a dropdown tile for string-based settings (e.g., language, theme)
  Widget _buildDropdownTile<T>({
    required String title,
    String? subtitle,
    required T currentValue,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    bool enabled = true,
  }) {
    return SettingTileWidget(
      title: title,
      subtitle: subtitle,
      trailingWidget: DropdownButton<T>(
        value: currentValue,
        items: items,
        onChanged: enabled ? onChanged : null,
        underline: Container(), 
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: enabled ? Theme.of(context).colorScheme.onSurfaceVariant : Theme.of(context).disabledColor,
        ),
        dropdownColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        iconEnabledColor: enabled ? Theme.of(context).colorScheme.primary : Theme.of(context).disabledColor,
        alignment: AlignmentDirectional.centerEnd,
        isDense: true,
      ),
      enabled: enabled,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AppSpacing spacing = theme.extension<AppSpacing>()!;

    return Scaffold(
      appBar: const CustomAppBar(mobileTitleText: 'Account Settings', showBackButton: true),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text('Error: ${state.message}'),
                backgroundColor: theme.colorScheme.error,
              ));
          } else if (state is SettingsUpdateSuccess) {
             ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(
                content: Text('Settings updated successfully!'),
                backgroundColor: Colors.green,
              ));
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading || (state is SettingsInitial && _currentUserId != null)) {
            // Show loading if explicitly loading OR if initial and we expect to load settings.
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SettingsError && state.userSettings == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.m),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Could not load settings: ${state.message}', textAlign: TextAlign.center),
                    SizedBox(height: spacing.m),
                    PrimaryButton(
                      text: 'Retry',
                      onPressed: () {
                         if (_currentUserId != null) {
                           context.read<SettingsBloc>().add(LoadUserSettings(_currentUserId!));
                         }
                      }
                    )
                  ],
                )
              )
            );
          }
          
          final settings = state.userSettings; // Now accessible from base SettingsState
          if (settings == null && _currentUserId == null && state is! SettingsLoading) {
            // This case means user is not identified and we are not currently trying to load.
            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.m),
                child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                      const Text('User not identified. Cannot load settings.'),
                      SizedBox(height: spacing.m),
                      PrimaryButton(text: "Go Back", onPressed: () { if(context.canPop()) context.pop(); })
                   ]
                )
              )
            );
          } else if (settings == null && _currentUserId != null && state is! SettingsLoading) {
             // This means we have a user ID, not loading, but settings are still null (e.g. after an error where previousSettings was null)
             return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.m),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Settings are not available. Please try again.'),
                    SizedBox(height: spacing.m),
                    PrimaryButton(
                      text: 'Retry Loading Settings',
                      onPressed: () {
                        context.read<SettingsBloc>().add(LoadUserSettings(_currentUserId!));
                      }
                    )
                  ],
                )
              )
            );
          }
          // At this point, settings should not be null if _currentUserId is not null and not loading.
          // However, to be safe with null safety if state logic has a hole, we check settings directly.
          if (settings == null) {
              return const Center(child: Text("Critical error: Settings are null despite checks. Please report this."));
          }

          return RefreshIndicator(
            onRefresh: () async {
              if (_currentUserId != null) {
                context.read<SettingsBloc>().add(LoadUserSettings(_currentUserId!));
              }
            },
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
                child: ListView(
                  padding: EdgeInsets.all(spacing.edge),
                  children: [
                    // SettingsGroupWidget(
                    //   title: 'General',
                    //   children: [
                    //     _buildDropdownTile<String>(
                    //       title: 'Language',
                    //       subtitle: 'App display language',
                    //       currentValue: settings.preferredLanguage ?? 'en',
                    //       items: const [
                    //         DropdownMenuItem(value: 'en', child: Text('English')),
                    //         DropdownMenuItem(value: 'fi', child: Text('Suomi (Finnish)')),
                    //         DropdownMenuItem(value: 'sv', child: Text('Svenska (Swedish)')),
                    //         // Add other supported languages
                    //       ],
                    //       onChanged: (newLang) {
                    //         if (newLang != null) {
                    //           context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                    //                 settings.copyWith(preferredLanguage: newLang),
                    //               ));
                    //         }
                    //       },
                    //     ),
                    //     _buildDropdownTile<String>(
                    //       title: 'Theme Mode',
                    //       subtitle: 'Choose your preferred app theme',
                    //       currentValue: settings.preferredColorMode ?? 'system',
                    //       items: const [
                    //         DropdownMenuItem(value: 'system', child: Text('System Default')),
                    //         DropdownMenuItem(value: 'light', child: Text('Light Mode')),
                    //         DropdownMenuItem(value: 'dark', child: Text('Dark Mode')),
                    //       ],
                    //       onChanged: (newTheme) {
                    //         if (newTheme != null) {
                    //           context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                    //                 settings.copyWith(preferredColorMode: newTheme),
                    //               ));
                    //           // TODO: Connect this to a ThemeService to actually change the theme dynamically
                    //         }
                    //       },
                    //     ),
                    //   ],
                    // ),
                    // SizedBox(height: spacing.l), // Remove this spacer too if the General section is the first one
                    // Notification Preferences Widget (already created)
                    if (_currentUserId != null) // Ensure userId is available before rendering
                      SettingsGroupWidget(
                        title: "Notification Settings",
                        children: [
                           NotificationPreferencesWidget(userSettings: settings, userId: _currentUserId!)
                        ],
                      ) 
                    else 
                      const Center(child: Text("Notification settings unavailable: User ID missing.")),
                    SizedBox(height: spacing.l),
                    SettingsGroupWidget(
                      title: 'Privacy & Data',
                      children: [
                        _buildSwitchTile(
                          title: 'Personalized Content',
                          subtitle: 'Allow us to personalize content based on your activity',
                          value: settings.dataProcessingForPersonalization ?? false,
                          onChanged: (value) {
                             context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                                    settings.copyWith(dataProcessingForPersonalization: value),
                                  ));
                          },
                        ),
                        SettingTileWidget(
                            title: 'Manage Your Data',
                            subtitle: 'Request or delete your personal data',
                            trailingWidget: const Icon(Icons.chevron_right),
                            onTap: () {
                              // TODO: Navigate to data management screen or show info dialog
                               ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Data Management feature coming soon!')),
                              );
                            }
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.l),
                    SettingsGroupWidget(
                      title: 'Accessibility',
                      children: [
                         _buildDropdownTile<String>(
                          title: 'Text Size',
                          subtitle: 'Adjust the app text size (Not yet implemented)',
                          currentValue: settings.accessibilityTextScaleFactor?.toString() ?? '1.0',
                          items: const [
                            DropdownMenuItem(value: '0.8', child: Text('Small')),
                            DropdownMenuItem(value: '1.0', child: Text('Normal')),
                            DropdownMenuItem(value: '1.2', child: Text('Large')),
                            DropdownMenuItem(value: '1.5', child: Text('Extra Large')),
                          ],
                          onChanged: (newScale) {
                            if (newScale != null) {
                               final scaleFactor = double.tryParse(newScale);
                               if (scaleFactor != null) {
                                 context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                                      settings.copyWith(accessibilityTextScaleFactor: scaleFactor),
                                    ));
                                 // TODO: Implement actual text scaling update in the app
                                 ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Text scaling update not yet implemented globally.')),
                                  );
                               }
                            }
                          },
                          // enabled: false, // Enable once fully implemented
                        ),
                        _buildSwitchTile(
                          title: 'High Contrast Mode',
                          subtitle: 'Improve visibility with higher contrast (Not yet implemented)',
                          value: settings.accessibilityHighContrastMode ?? false,
                          onChanged: (value) {
                             context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                                    settings.copyWith(accessibilityHighContrastMode: value),
                                  ));
                             // TODO: Implement high contrast theme update
                             ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('High Contrast Mode not yet implemented.')),
                              );
                          },
                          // enabled: false, // Enable once fully implemented
                        ),
                      ],
                    ),
                     SizedBox(height: spacing.l),
                     SettingsGroupWidget(
                        title: 'Security',
                        children: [
                            SettingTileWidget(
                                title: 'Change Password',
                                trailingWidget: const Icon(Icons.chevron_right),
                                onTap: () {
                                    // TODO: Navigate to change password screen
                                    context.go('/profile/change-password'); // Assuming this route exists
                                }
                            ),
                        ]
                     ),
                    SizedBox(height: spacing.xxl), // Changed from xxxl to xxl for now
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}