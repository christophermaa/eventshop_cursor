/// Placeholder for NotificationPreferencesWidget
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/user_settings_model.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/settings_bloc/settings_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/settings_group_widget.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/setting_tile_widget.dart';

/// A widget dedicated to displaying and managing notification preferences.
/// It groups various notification toggles and interacts with the [SettingsBloc].
/// 
/// Requires [userSettings] to display current values and [userId] for context if needed,
/// though typically updates go through the BLoC which already knows the user context.
class NotificationPreferencesWidget extends StatelessWidget {
  final UserSettingsModel userSettings;
  final String userId; // May not be strictly needed if all actions go via BLoC that holds user context

  const NotificationPreferencesWidget({
    super.key,
    required this.userSettings,
    required this.userId, // Keep for now, might simplify if BLoC handles all context
  });

  @override
  Widget build(BuildContext context) {
    // The SettingsBloc state is already passed via userSettings property, 
    // so direct BlocBuilder might be redundant here unless reacting to live updates
    // not reflected in the passed userSettings. For now, assume userSettings is current.

    final UserSettingsModel settings = userSettings; // Use the passed settings

    // Helper to create Switch and dispatch event
    Widget _buildToggle({
      required String title,
      String? subtitle,
      required bool currentValue,
      required UserSettingsModel Function(UserSettingsModel currentSettings, bool newValue) settingsUpdater,
      // bool masterSwitchEnabled = true, // Removed, children always enabled
    }) {
      return SettingTileWidget(
        title: title,
        subtitle: subtitle,
        enabled: true, // Always enabled
        trailingWidget: Switch(
          value: currentValue,
          onChanged: (bool newValue) {
                  context.read<SettingsBloc>().add(UpdateUserSettingsRequested(settingsUpdater(settings, newValue)));
                },
        ),
        onTap: () {
                context.read<SettingsBloc>().add(UpdateUserSettingsRequested(settingsUpdater(settings, !currentValue)));
              },
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          _buildExpansionTileGroup(
            context: context,
            title: 'Master Notification Controls',
            settings: settings,
            initiallyExpanded: false,
            children: [
              _buildToggle(
                title: 'Allow Email Notifications',
                currentValue: settings.allowAllEmailNotifications,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(allowAllEmailNotifications: val);
                  if (!val) { // If master email is turned OFF
                    newModel = newModel.copyWith(
                      emailOrderConfirmations: false,
                      emailEventUpdatesAndReminders: false,
                      emailCancellationsAndRefunds: false,
                      emailAccountActivity: false,
                      emailReviewRequests: false,
                      emailNewsletterGeneral: false,
                      emailNewEventsInPreferredCategories: false,
                      emailEventsInHomeCity: false,
                      emailSavedEventAlerts: false,
                      emailOrganizerPromotionsFollowed: false,
                    );
                  }
                  return newModel;
                },
              ),
              _buildToggle(
                title: 'Allow Push Notifications',
                currentValue: settings.allowAllPushNotifications,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(allowAllPushNotifications: val);
                  if (!val) { // If master push is turned OFF
                    newModel = newModel.copyWith(
                      pushOrderConfirmationsAndTickets: false,
                      pushEventUpdatesAndReminders: false,
                      pushCancellationsAndRefunds: false,
                      pushAccountActivity: false,
                      pushNewEventsInPreferredCategories: false,
                      pushEventsInHomeCityNearby: false,
                      pushSavedEventAlerts: false,
                      pushOrganizerPromotionsFollowed: false,
                      pushFlashSalesAndSpecialOffers: false,
                    );
                  }
                  return newModel;
                },
              ),
            ],
          ),
          _buildExpansionTileGroup(
            context: context,
            title: 'Email Notifications - Transactional',
            settings: settings,
            initiallyExpanded: false,
            children: [
              _buildToggle(
                title: 'Order Confirmations & Tickets',
                currentValue: settings.emailOrderConfirmations,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailOrderConfirmations: val);
                  if (val && !newModel.allowAllEmailNotifications) { // If child ON and master OFF
                    newModel = newModel.copyWith(allowAllEmailNotifications: true);
                  }
                  return newModel;
                },
                // masterSwitchEnabled: settings.allowAllEmailNotifications, // Removed
              ),
              _buildToggle(
                title: 'Event Updates & Reminders',
                currentValue: settings.emailEventUpdatesAndReminders,
                 settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailEventUpdatesAndReminders: val);
                  if (val && !newModel.allowAllEmailNotifications) {
                    newModel = newModel.copyWith(allowAllEmailNotifications: true);
                  }
                  return newModel;
                },
              ),
              _buildToggle(
                title: 'Cancellations & Refunds',
                currentValue: settings.emailCancellationsAndRefunds,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailCancellationsAndRefunds: val);
                  if (val && !newModel.allowAllEmailNotifications) {
                    newModel = newModel.copyWith(allowAllEmailNotifications: true);
                  }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Account Activity (Security Alerts, etc.)',
                currentValue: settings.emailAccountActivity,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailAccountActivity: val);
                  if (val && !newModel.allowAllEmailNotifications) {
                    newModel = newModel.copyWith(allowAllEmailNotifications: true);
                  }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Review Requests after Events',
                currentValue: settings.emailReviewRequests,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailReviewRequests: val);
                  if (val && !newModel.allowAllEmailNotifications) {
                    newModel = newModel.copyWith(allowAllEmailNotifications: true);
                  }
                  return newModel;
                },
              ),
            ],
          ),
          _buildExpansionTileGroup(
            context: context,
            title: 'Email Notifications - Marketing & Discovery',
            settings: settings,
            initiallyExpanded: false,
            children: [
              _buildToggle(
                title: 'General Newsletter',
                currentValue: settings.emailNewsletterGeneral,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailNewsletterGeneral: val);
                  if (val && !newModel.allowAllEmailNotifications) { newModel = newModel.copyWith(allowAllEmailNotifications: true); }
                  return newModel;
                },
              ),
              _buildToggle(
                title: 'New Events in Preferred Categories',
                currentValue: settings.emailNewEventsInPreferredCategories,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailNewEventsInPreferredCategories: val);
                  if (val && !newModel.allowAllEmailNotifications) { newModel = newModel.copyWith(allowAllEmailNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Events in Your Home City',
                currentValue: settings.emailEventsInHomeCity,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailEventsInHomeCity: val);
                  if (val && !newModel.allowAllEmailNotifications) { newModel = newModel.copyWith(allowAllEmailNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Alerts for Saved/Favorited Events',
                currentValue: settings.emailSavedEventAlerts,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailSavedEventAlerts: val);
                  if (val && !newModel.allowAllEmailNotifications) { newModel = newModel.copyWith(allowAllEmailNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Promotions from Followed Organizers',
                currentValue: settings.emailOrganizerPromotionsFollowed,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(emailOrganizerPromotionsFollowed: val);
                  if (val && !newModel.allowAllEmailNotifications) { newModel = newModel.copyWith(allowAllEmailNotifications: true); }
                  return newModel;
                },
              ),
            ],
          ),
          _buildExpansionTileGroup(
            context: context,
            title: 'Push Notifications - Transactional',
            settings: settings,
            initiallyExpanded: false,
            children: [
              _buildToggle(
                title: 'Order Confirmations & Tickets',
                currentValue: settings.pushOrderConfirmationsAndTickets,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushOrderConfirmationsAndTickets: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
              _buildToggle(
                title: 'Event Updates & Reminders',
                currentValue: settings.pushEventUpdatesAndReminders,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushEventUpdatesAndReminders: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
              _buildToggle(
                title: 'Cancellations & Refunds',
                currentValue: settings.pushCancellationsAndRefunds,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushCancellationsAndRefunds: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Account Activity (Security Alerts, etc.)',
                currentValue: settings.pushAccountActivity,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushAccountActivity: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
            ],
          ),
           _buildExpansionTileGroup(
            context: context,
            title: 'Push Notifications - Marketing & Discovery',
            settings: settings,
            initiallyExpanded: false,
            children: [
              _buildToggle(
                title: 'New Events in Preferred Categories',
                currentValue: settings.pushNewEventsInPreferredCategories,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushNewEventsInPreferredCategories: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
              _buildToggle(
                title: 'Events in Your Home City / Nearby',
                currentValue: settings.pushEventsInHomeCityNearby,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushEventsInHomeCityNearby: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Alerts for Saved/Favorited Events',
                currentValue: settings.pushSavedEventAlerts,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushSavedEventAlerts: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Promotions from Followed Organizers',
                currentValue: settings.pushOrganizerPromotionsFollowed,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushOrganizerPromotionsFollowed: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
               _buildToggle(
                title: 'Flash Sales & Special Offers',
                currentValue: settings.pushFlashSalesAndSpecialOffers,
                settingsUpdater: (currentModel, val) {
                  var newModel = currentModel.copyWith(pushFlashSalesAndSpecialOffers: val);
                  if (val && !newModel.allowAllPushNotifications) { newModel = newModel.copyWith(allowAllPushNotifications: true); }
                  return newModel;
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // New helper for ExpansionTile groups
  Widget _buildExpansionTileGroup({
    required BuildContext context,
    required String title,
    required UserSettingsModel settings, // Pass settings for context if needed inside
    required List<Widget> children,
    bool initiallyExpanded = false,
  }) {
    final theme = Theme.of(context);
    return ExpansionTile(
        title: Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith( 
             fontWeight: FontWeight.w600,
          ),
        ),
        initiallyExpanded: initiallyExpanded, 
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
        children: children,
      );
  }
} 