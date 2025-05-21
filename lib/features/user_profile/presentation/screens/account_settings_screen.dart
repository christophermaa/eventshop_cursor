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
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(mobileTitleText: l10n.accountSettingsScreenTitle, showBackButton: true),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text('${l10n.errorPrefix}${state.message}'),
                backgroundColor: theme.colorScheme.error,
              ));
          } else if (state is SettingsUpdateSuccess) {
             ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(l10n.settingsUpdatedSuccessfully),
                backgroundColor: Colors.green,
              ));
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading || (state is SettingsInitial && _currentUserId != null)) {
            return Center(child: Text(l10n.loading));
          }

          if (state is SettingsError && state.userSettings == null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.m),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${l10n.couldNotLoadSettings}${state.message}', textAlign: TextAlign.center),
                    SizedBox(height: spacing.m),
                    PrimaryButton(
                      text: l10n.retry,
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
          
          final settings = state.userSettings;
          if (settings == null && _currentUserId == null && state is! SettingsLoading) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.m),
                child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                      Text(l10n.userNotIdentifiedCannotLoadSettings),
                      SizedBox(height: spacing.m),
                      PrimaryButton(text: l10n.goBackButton, onPressed: () { if(context.canPop()) context.pop(); })
                   ]
                )
              )
            );
          } else if (settings == null && _currentUserId != null && state is! SettingsLoading) {
             return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.m),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.settingsUnavailablePleaseTryAgain),
                    SizedBox(height: spacing.m),
                    PrimaryButton(
                      text: l10n.retryLoadingSettingsButton,
                      onPressed: () {
                        context.read<SettingsBloc>().add(LoadUserSettings(_currentUserId!));
                      }
                    )
                  ],
                )
              )
            );
          }
          
          if (settings == null) {
              return Center(child: Text(l10n.criticalErrorSettingsNull));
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
                    if (_currentUserId != null) 
                      SettingsGroupWidget(
                        title: l10n.notificationSettingsTitle,
                        children: [
                           NotificationPreferencesWidget(userSettings: settings, userId: _currentUserId!)
                        ],
                      ) 
                    else 
                      Center(child: Text(l10n.notificationSettingsUnavailableUserIdMissing)),
                    SizedBox(height: spacing.l),
                    SettingsGroupWidget(
                      title: l10n.privacyAndDataTitle,
                      children: [
                        _buildSwitchTile(
                          title: l10n.personalizedContentTitle,
                          subtitle: l10n.personalizedContentSubtitle,
                          value: settings.dataProcessingForPersonalization ?? false,
                          onChanged: (value) {
                             context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                                    settings.copyWith(dataProcessingForPersonalization: value),
                                  ));
                          },
                        ),
                        SettingTileWidget(
                            title: l10n.manageYourDataTitle,
                            subtitle: l10n.manageYourDataSubtitle,
                            trailingWidget: const Icon(Icons.chevron_right),
                            onTap: () {
                               ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.dataManagementFeatureComingSoon)),
                              );
                            }
                        ),
                      ],
                    ),
                    SizedBox(height: spacing.l),
                    SettingsGroupWidget(
                      title: l10n.accessibilityTitle,
                      children: [
                         _buildDropdownTile<String>(
                          title: l10n.textSizeTitle,
                          subtitle: l10n.textSizeSubtitle,
                          currentValue: settings.accessibilityTextScaleFactor?.toString() ?? '1.0',
                          items: [
                            DropdownMenuItem(value: '0.8', child: Text(l10n.textSizeSmall)),
                            DropdownMenuItem(value: '1.0', child: Text(l10n.textSizeNormal)),
                            DropdownMenuItem(value: '1.2', child: Text(l10n.textSizeLarge)),
                            DropdownMenuItem(value: '1.5', child: Text(l10n.textSizeExtraLarge)),
                          ],
                          onChanged: (newScale) {
                            if (newScale != null) {
                               final scaleFactor = double.tryParse(newScale);
                               if (scaleFactor != null) {
                                 context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                                      settings.copyWith(accessibilityTextScaleFactor: scaleFactor),
                                    ));
                                 ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(l10n.textScalingNotImplemented)),
                                  );
                               }
                            }
                          },
                        ),
                        _buildSwitchTile(
                          title: l10n.highContrastModeTitle,
                          subtitle: l10n.highContrastModeSubtitle,
                          value: settings.accessibilityHighContrastMode ?? false,
                          onChanged: (value) {
                             context.read<SettingsBloc>().add(UpdateUserSettingsRequested(
                                    settings.copyWith(accessibilityHighContrastMode: value),
                                  ));
                             ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.highContrastModeNotImplemented)),
                              );
                          },
                        ),
                      ],
                    ),
                     SizedBox(height: spacing.l),
                     SettingsGroupWidget(
                        title: l10n.securityTitle,
                        children: [
                            SettingTileWidget(
                                title: l10n.changePasswordButton,
                                trailingWidget: const Icon(Icons.chevron_right),
                                onTap: () {
                                    context.go('/profile/change-password');
                                }
                            ),
                        ]
                     ),
                    SizedBox(height: spacing.xxl),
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