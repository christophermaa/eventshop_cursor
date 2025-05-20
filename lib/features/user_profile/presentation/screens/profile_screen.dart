/// Placeholder for ProfileScreen
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart'; // For navigation
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_state.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/profile_summary_widget.dart';
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart'; // Assuming a shared custom app bar
import 'package:eventshop_cursor/shared/widgets/buttons/primary_button.dart'; // Assuming shared primary button
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/setting_tile_widget.dart';
import 'package:eventshop_cursor/core/config/app_constants.dart';

/// The main screen for user profile and navigation to related user-centric features.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadCurrentUserProfileAndSettings();
  }

  void _loadCurrentUserProfileAndSettings() {
    final authState = context.read<AuthBloc>().state;
    if (authState.status == AuthStatus.authenticated) {
      if (authState.user.id.isNotEmpty) {
        _currentUserId = authState.user.id;
        context.read<ProfileBloc>().add(LoadProfile(_currentUserId!));
        context.read<SettingsBloc>().add(LoadUserSettings(_currentUserId!));
        if (mounted) {
          setState(() {});
        }
      } else {
        print("ProfileScreen: User ID is empty even though authenticated.");
        _currentUserId = null;
        if (mounted) {
          setState(() {});
        }
      }
    } else {
      print("ProfileScreen: User not authenticated. Status: ${authState.status}");
      _currentUserId = null;
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status != AuthStatus.authenticated && _currentUserId != null) {
          // User logged out or session expired
          setState(() {
            _currentUserId = null;
          });
          context.read<ProfileBloc>().add(ClearProfile()); 
          context.read<SettingsBloc>().add(ClearSettings());
        } else if (state.status == AuthStatus.authenticated && _currentUserId != state.user.id) {
          // User changed or logged in
           _loadCurrentUserProfileAndSettings();
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(
          mobileTitleText: 'My Profile',
          onMenuPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ), 
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
            child: RefreshIndicator(
              onRefresh: () async {
                 if (_currentUserId != null && _currentUserId!.isNotEmpty) {
                  context.read<ProfileBloc>().add(LoadProfile(_currentUserId!));
                }
              },
              child: ListView(
                padding: EdgeInsets.all(spacing.edge),
                children: [
                  if (_currentUserId != null && _currentUserId!.isNotEmpty) 
                    ProfileSummaryWidget(userId: _currentUserId!, avatarEditable: false)
                  else 
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: spacing.xxl), 
                      child: const Center(child: Text('Please log in to view your profile.')),
                    ),
                  SizedBox(height: spacing.xl),
                  _buildNavigationTile(
                    context,
                    icon: Icons.list_alt_outlined,
                    title: 'My Orders',
                    subtitle: 'View your past orders and tickets',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('My Orders feature coming soon!')),
                      );
                    },
                    enabled: _currentUserId != null && _currentUserId!.isNotEmpty,
                  ),
                  _buildNavigationTile(
                    context,
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Wallet / Payment Methods',
                    subtitle: 'Manage your saved payment options',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Wallet feature coming soon!')),
                      );
                    },
                    enabled: _currentUserId != null && _currentUserId!.isNotEmpty,
                  ),
                  _buildNavigationTile(
                    context,
                    icon: Icons.storefront_outlined,
                    title: 'Followed Organizations',
                    subtitle: 'See updates from organizations you follow',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Followed Organizations feature coming soon!')),
                      );
                    },
                    enabled: _currentUserId != null && _currentUserId!.isNotEmpty,
                  ),
                  const Divider(), // Divider after Followed Organizations
                  // App Settings Section - Moved here
                  if (_currentUserId != null && _currentUserId!.isNotEmpty)
                    _buildAppSettingsSection(context, spacing),
                  const Divider(), // Divider before Edit Profile
                  _buildNavigationTile(
                    context,
                    icon: Icons.edit_outlined,
                    title: 'Edit Profile',
                    onTap: () {
                      context.go('/profile/edit'); 
                    },
                     enabled: _currentUserId != null && _currentUserId!.isNotEmpty, 
                  ),
                  _buildNavigationTile(
                    context,
                    icon: Icons.manage_accounts_outlined,
                    title: 'Account Settings',
                    onTap: () {
                      context.go('/profile/settings');
                    },
                     enabled: _currentUserId != null && _currentUserId!.isNotEmpty,
                  ),
                  const Divider(),
                  SizedBox(height: spacing.l),
                  if (_currentUserId != null && _currentUserId!.isNotEmpty) 
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: spacing.m),
                      child: PrimaryButton(
                        text: 'Logout',
                        onPressed: () {
                          context.read<AuthBloc>().add(AuthSignOutRequested()); 
                           ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                 const SnackBar(content: Text('Logging out...')),
                              );
                        },
                        icon: Icons.logout,
                        isDestructive: true,
                      ),
                    ),
                  SizedBox(height: spacing.xxl), 
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationTile(BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool enabled = true, 
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: enabled ? theme.colorScheme.primary : theme.disabledColor),
      title: Text(
        title, 
        style: theme.textTheme.titleMedium?.copyWith(color: enabled ? null : theme.disabledColor)
      ),
      subtitle: subtitle != null 
        ? Text(
            subtitle, 
            style: theme.textTheme.bodySmall?.copyWith(color: enabled ? null : theme.disabledColor.withOpacity(0.7))
          )
        : null,
      trailing: Icon(Icons.chevron_right, color: enabled ? theme.colorScheme.outline : theme.disabledColor.withOpacity(0.5)),
      onTap: enabled ? onTap : null,
      enabled: enabled,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4), 
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Theme.of(context).extension<AppSpacing>()!.borderRadiusMedium),
      ),
      hoverColor: enabled ? theme.colorScheme.primaryContainer.withOpacity(0.1) : Colors.transparent,
    );
  }

  // New method to build App Settings Section
  Widget _buildAppSettingsSection(BuildContext context, AppSpacing spacing) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        if (settingsState is SettingsLoaded) {
          final settings = settingsState.userSettings!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDropdownSettingTile<String>(
                context: context,
                leadingIcon: Icons.translate_outlined,
                title: 'Language',
                currentValue: settings.preferredLanguage ?? 'en',
                items: const [
                  DropdownMenuItem(value: 'en', child: Text('English')),
                  DropdownMenuItem(value: 'fi', child: Text('Suomi (Finnish)')),
                  DropdownMenuItem(value: 'sv', child: Text('Svenska (Swedish)')),
                  // Add other languages as needed
                ],
                onChanged: (newValue) {
                  if (newValue != null && _currentUserId != null) {
                    context.read<SettingsBloc>().add(
                          UpdateUserSettingsRequested(
                            settings.copyWith(preferredLanguage: newValue),
                          ),
                        );
                  }
                },
              ),
              _buildDropdownSettingTile<String>(
                context: context,
                leadingIcon: Icons.brightness_medium_outlined,
                title: 'Theme Mode',
                currentValue: settings.preferredColorMode ?? 'system',
                items: const [
                  DropdownMenuItem(value: 'system', child: Text('System Default')),
                  DropdownMenuItem(value: 'light', child: Text('Light Mode')),
                  DropdownMenuItem(value: 'dark', child: Text('Dark Mode')),
                ],
                onChanged: (newValue) {
                  if (newValue != null && _currentUserId != null) {
                    context.read<SettingsBloc>().add(
                          UpdateUserSettingsRequested(
                            settings.copyWith(preferredColorMode: newValue),
                          ),
                        );
                    // TODO: Optionally, apply theme change immediately via a ThemeService
                  }
                },
              ),
              SizedBox(height: spacing.s), // Add some spacing before the next section divider
            ],
          );
        }
        return const SizedBox.shrink(); // Or a loading indicator
      },
    );
  }

  // Helper for dropdowns in app settings
  Widget _buildDropdownSettingTile<T>({
    required BuildContext context,
    required String title,
    IconData? leadingIcon,
    required T currentValue,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return SettingTileWidget(
        leadingIcon: leadingIcon != null ? Icon(leadingIcon) : null,
        title: title,
        trailingWidget: DropdownButton<T>(
            value: currentValue,
            items: items,
            onChanged: onChanged,
            underline: const SizedBox.shrink(),
            style: Theme.of(context).textTheme.bodyMedium,
            isDense: true,
            focusColor: Colors.transparent,
            alignment: AlignmentDirectional.centerEnd,
          ),
      );
  }
} 