import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Represents user-configurable settings.
/// This model is based on the `user_settings` table in the database.
class UserSettingsModel extends Equatable {
  final String profileId;
  final DateTime? updatedAt;

  // Localization & Display
  final String preferredLanguage;
  final String preferredTimezone;
  final String preferredCurrency;
  final String preferredColorMode; // 'light', 'dark', 'system'

  // Notification Settings - General
  final bool allowAllEmailNotifications;
  final bool allowAllPushNotifications;

  // Notification Settings - Email (Transactional & Informational)
  final bool emailOrderConfirmations;
  final bool emailEventUpdatesAndReminders;
  final bool emailCancellationsAndRefunds;
  final bool emailAccountActivity;
  final bool emailReviewRequests;

  // Notification Settings - Email (Marketing & Discovery)
  final bool emailNewsletterGeneral;
  final bool emailNewEventsInPreferredCategories;
  final bool emailEventsInHomeCity;
  final bool emailSavedEventAlerts;
  final bool emailOrganizerPromotionsFollowed;

  // Notification Settings - Push (Transactional & Informational)
  final bool pushOrderConfirmationsAndTickets;
  final bool pushEventUpdatesAndReminders;
  final bool pushCancellationsAndRefunds;
  final bool pushAccountActivity;

  // Notification Settings - Push (Marketing & Discovery)
  final bool pushNewEventsInPreferredCategories;
  final bool pushEventsInHomeCityNearby;
  final bool pushSavedEventAlerts;
  final bool pushOrganizerPromotionsFollowed;
  final bool pushFlashSalesAndSpecialOffers;

  // Privacy & Data Settings
  final String profileVisibility; // 'public', 'friends_only', 'private'
  final bool activitySharing;
  final bool dataProcessingForPersonalization;

  // Accessibility Settings
  final bool accessibilityHighContrastMode;
  final bool accessibilityReducedMotion;
  final double? accessibilityTextScaleFactor;

  final String? homeCountryCode;
  final String? homeCity;
  final bool? marketingConsent;
  final Map<String, bool>? notificationPreferencesJson;

  const UserSettingsModel({
    required this.profileId,
    this.updatedAt,
    this.preferredLanguage = 'en',
    this.preferredTimezone = 'Europe/Helsinki',
    this.preferredCurrency = 'EUR',
    this.preferredColorMode = 'system',
    this.allowAllEmailNotifications = true,
    this.allowAllPushNotifications = true,
    this.emailOrderConfirmations = true,
    this.emailEventUpdatesAndReminders = true,
    this.emailCancellationsAndRefunds = true,
    this.emailAccountActivity = true,
    this.emailReviewRequests = false,
    this.emailNewsletterGeneral = false,
    this.emailNewEventsInPreferredCategories = false,
    this.emailEventsInHomeCity = false,
    this.emailSavedEventAlerts = false,
    this.emailOrganizerPromotionsFollowed = false,
    this.pushOrderConfirmationsAndTickets = true,
    this.pushEventUpdatesAndReminders = true,
    this.pushCancellationsAndRefunds = true,
    this.pushAccountActivity = true,
    this.pushNewEventsInPreferredCategories = false,
    this.pushEventsInHomeCityNearby = false,
    this.pushSavedEventAlerts = false,
    this.pushOrganizerPromotionsFollowed = false,
    this.pushFlashSalesAndSpecialOffers = false,
    this.profileVisibility = 'private',
    this.activitySharing = false,
    this.dataProcessingForPersonalization = true,
    this.accessibilityHighContrastMode = false,
    this.accessibilityReducedMotion = false,
    this.accessibilityTextScaleFactor,
    this.homeCountryCode,
    this.homeCity,
    this.marketingConsent,
    this.notificationPreferencesJson,
  });

  factory UserSettingsModel.fromJson(Map<String, dynamic> json) {
    Map<String, bool>? notifications;
    if (json['notification_preferences_json'] != null &&
        json['notification_preferences_json'] is Map) {
      notifications = (json['notification_preferences_json'] as Map)
          .map((key, value) => MapEntry(key.toString(), value as bool));
    }

    return UserSettingsModel(
      profileId: json['profile_id'] as String,
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
      preferredLanguage: json['preferred_language'] as String? ?? 'en',
      preferredTimezone: json['preferred_timezone'] as String? ?? 'Europe/Helsinki',
      preferredCurrency: json['preferred_currency'] as String? ?? 'EUR',
      preferredColorMode: json['preferred_color_mode'] as String? ?? 'system',
      allowAllEmailNotifications: json['allow_all_email_notifications'] as bool? ?? true,
      allowAllPushNotifications: json['allow_all_push_notifications'] as bool? ?? true,
      emailOrderConfirmations: json['email_order_confirmations'] as bool? ?? true,
      emailEventUpdatesAndReminders: json['email_event_updates_and_reminders'] as bool? ?? true,
      emailCancellationsAndRefunds: json['email_cancellations_and_refunds'] as bool? ?? true,
      emailAccountActivity: json['email_account_activity'] as bool? ?? true,
      emailReviewRequests: json['email_review_requests'] as bool? ?? false,
      emailNewsletterGeneral: json['email_newsletter_general'] as bool? ?? false,
      emailNewEventsInPreferredCategories: 
          json['email_new_events_in_preferred_categories'] as bool? ?? false,
      emailEventsInHomeCity: json['email_events_in_home_city'] as bool? ?? false,
      emailSavedEventAlerts: json['email_saved_event_alerts'] as bool? ?? false,
      emailOrganizerPromotionsFollowed: 
          json['email_organizer_promotions_followed'] as bool? ?? false,
      pushOrderConfirmationsAndTickets: 
          json['push_order_confirmations_and_tickets'] as bool? ?? true,
      pushEventUpdatesAndReminders: 
          json['push_event_updates_and_reminders'] as bool? ?? true,
      pushCancellationsAndRefunds: json['push_cancellations_and_refunds'] as bool? ?? true,
      pushAccountActivity: json['push_account_activity'] as bool? ?? true,
      pushNewEventsInPreferredCategories: 
          json['push_new_events_in_preferred_categories'] as bool? ?? false,
      pushEventsInHomeCityNearby: 
          json['push_events_in_home_city_nearby'] as bool? ?? false,
      pushSavedEventAlerts: json['push_saved_event_alerts'] as bool? ?? false,
      pushOrganizerPromotionsFollowed: 
          json['push_organizer_promotions_followed'] as bool? ?? false,
      pushFlashSalesAndSpecialOffers: 
          json['push_flash_sales_and_special_offers'] as bool? ?? false,
      profileVisibility: json['profile_visibility'] as String? ?? 'private',
      activitySharing: json['activity_sharing'] as bool? ?? false,
      dataProcessingForPersonalization: 
          json['data_processing_for_personalization'] as bool? ?? true,
      accessibilityHighContrastMode: 
          json['accessibility_high_contrast_mode'] as bool? ?? false,
      accessibilityReducedMotion: 
          json['accessibility_reduced_motion'] as bool? ?? false,
      accessibilityTextScaleFactor: 
          (json['accessibility_text_scale_factor'] as num?)?.toDouble(),
      homeCountryCode: json['home_country_code'] as String?,
      homeCity: json['home_city'] as String?,
      marketingConsent: json['marketing_consent'] as bool?,
      notificationPreferencesJson: notifications,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      // 'updated_at': updatedAt?.toIso8601String(), // Usually handled by DB
      'preferred_language': preferredLanguage,
      'preferred_timezone': preferredTimezone,
      'preferred_currency': preferredCurrency,
      'preferred_color_mode': preferredColorMode,
      'allow_all_email_notifications': allowAllEmailNotifications,
      'allow_all_push_notifications': allowAllPushNotifications,
      'email_order_confirmations': emailOrderConfirmations,
      'email_event_updates_and_reminders': emailEventUpdatesAndReminders,
      'email_cancellations_and_refunds': emailCancellationsAndRefunds,
      'email_account_activity': emailAccountActivity,
      'email_review_requests': emailReviewRequests,
      'email_newsletter_general': emailNewsletterGeneral,
      'email_new_events_in_preferred_categories': emailNewEventsInPreferredCategories,
      'email_events_in_home_city': emailEventsInHomeCity,
      'email_saved_event_alerts': emailSavedEventAlerts,
      'email_organizer_promotions_followed': emailOrganizerPromotionsFollowed,
      'push_order_confirmations_and_tickets': pushOrderConfirmationsAndTickets,
      'push_event_updates_and_reminders': pushEventUpdatesAndReminders,
      'push_cancellations_and_refunds': pushCancellationsAndRefunds,
      'push_account_activity': pushAccountActivity,
      'push_new_events_in_preferred_categories': pushNewEventsInPreferredCategories,
      'push_events_in_home_city_nearby': pushEventsInHomeCityNearby,
      'push_saved_event_alerts': pushSavedEventAlerts,
      'push_organizer_promotions_followed': pushOrganizerPromotionsFollowed,
      'push_flash_sales_and_special_offers': pushFlashSalesAndSpecialOffers,
      'profile_visibility': profileVisibility,
      'activity_sharing': activitySharing,
      'data_processing_for_personalization': dataProcessingForPersonalization,
      'accessibility_high_contrast_mode': accessibilityHighContrastMode,
      'accessibility_reduced_motion': accessibilityReducedMotion,
      if (accessibilityTextScaleFactor != null) 
        'accessibility_text_scale_factor': accessibilityTextScaleFactor,
      if (homeCountryCode != null) 'home_country_code': homeCountryCode,
      if (homeCity != null) 'home_city': homeCity,
      if (marketingConsent != null) 'marketing_consent': marketingConsent,
      if (notificationPreferencesJson != null)
        'notification_preferences_json': notificationPreferencesJson,
    };
  }
  
  UserSettingsModel copyWith({
    String? profileId,
    DateTime? updatedAt,
    String? preferredLanguage,
    String? preferredTimezone,
    String? preferredCurrency,
    String? preferredColorMode,
    bool? allowAllEmailNotifications,
    bool? allowAllPushNotifications,
    bool? emailOrderConfirmations,
    bool? emailEventUpdatesAndReminders,
    bool? emailCancellationsAndRefunds,
    bool? emailAccountActivity,
    bool? emailReviewRequests,
    bool? emailNewsletterGeneral,
    bool? emailNewEventsInPreferredCategories,
    bool? emailEventsInHomeCity,
    bool? emailSavedEventAlerts,
    bool? emailOrganizerPromotionsFollowed,
    bool? pushOrderConfirmationsAndTickets,
    bool? pushEventUpdatesAndReminders,
    bool? pushCancellationsAndRefunds,
    bool? pushAccountActivity,
    bool? pushNewEventsInPreferredCategories,
    bool? pushEventsInHomeCityNearby,
    bool? pushSavedEventAlerts,
    bool? pushOrganizerPromotionsFollowed,
    bool? pushFlashSalesAndSpecialOffers,
    String? profileVisibility,
    bool? activitySharing,
    bool? dataProcessingForPersonalization,
    bool? accessibilityHighContrastMode,
    bool? accessibilityReducedMotion,
    double? accessibilityTextScaleFactor,
    String? homeCountryCode,
    String? homeCity,
    bool? marketingConsent,
    Map<String, bool>? notificationPreferencesJson,
  }) {
    return UserSettingsModel(
      profileId: profileId ?? this.profileId,
      updatedAt: updatedAt ?? this.updatedAt,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      preferredTimezone: preferredTimezone ?? this.preferredTimezone,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      preferredColorMode: preferredColorMode ?? this.preferredColorMode,
      allowAllEmailNotifications: allowAllEmailNotifications ?? this.allowAllEmailNotifications,
      allowAllPushNotifications: allowAllPushNotifications ?? this.allowAllPushNotifications,
      emailOrderConfirmations: emailOrderConfirmations ?? this.emailOrderConfirmations,
      emailEventUpdatesAndReminders: emailEventUpdatesAndReminders ?? this.emailEventUpdatesAndReminders,
      emailCancellationsAndRefunds: emailCancellationsAndRefunds ?? this.emailCancellationsAndRefunds,
      emailAccountActivity: emailAccountActivity ?? this.emailAccountActivity,
      emailReviewRequests: emailReviewRequests ?? this.emailReviewRequests,
      emailNewsletterGeneral: emailNewsletterGeneral ?? this.emailNewsletterGeneral,
      emailNewEventsInPreferredCategories: emailNewEventsInPreferredCategories ?? this.emailNewEventsInPreferredCategories,
      emailEventsInHomeCity: emailEventsInHomeCity ?? this.emailEventsInHomeCity,
      emailSavedEventAlerts: emailSavedEventAlerts ?? this.emailSavedEventAlerts,
      emailOrganizerPromotionsFollowed: emailOrganizerPromotionsFollowed ?? this.emailOrganizerPromotionsFollowed,
      pushOrderConfirmationsAndTickets: pushOrderConfirmationsAndTickets ?? this.pushOrderConfirmationsAndTickets,
      pushEventUpdatesAndReminders: pushEventUpdatesAndReminders ?? this.pushEventUpdatesAndReminders,
      pushCancellationsAndRefunds: pushCancellationsAndRefunds ?? this.pushCancellationsAndRefunds,
      pushAccountActivity: pushAccountActivity ?? this.pushAccountActivity,
      pushNewEventsInPreferredCategories: pushNewEventsInPreferredCategories ?? this.pushNewEventsInPreferredCategories,
      pushEventsInHomeCityNearby: pushEventsInHomeCityNearby ?? this.pushEventsInHomeCityNearby,
      pushSavedEventAlerts: pushSavedEventAlerts ?? this.pushSavedEventAlerts,
      pushOrganizerPromotionsFollowed: pushOrganizerPromotionsFollowed ?? this.pushOrganizerPromotionsFollowed,
      pushFlashSalesAndSpecialOffers: pushFlashSalesAndSpecialOffers ?? this.pushFlashSalesAndSpecialOffers,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      activitySharing: activitySharing ?? this.activitySharing,
      dataProcessingForPersonalization: dataProcessingForPersonalization ?? this.dataProcessingForPersonalization,
      accessibilityHighContrastMode: accessibilityHighContrastMode ?? this.accessibilityHighContrastMode,
      accessibilityReducedMotion: accessibilityReducedMotion ?? this.accessibilityReducedMotion,
      accessibilityTextScaleFactor: accessibilityTextScaleFactor ?? this.accessibilityTextScaleFactor,
      homeCountryCode: homeCountryCode ?? this.homeCountryCode,
      homeCity: homeCity ?? this.homeCity,
      marketingConsent: marketingConsent ?? this.marketingConsent,
      notificationPreferencesJson: notificationPreferencesJson ?? this.notificationPreferencesJson,
    );
  }

  @override
  List<Object?> get props => [
        profileId,
        updatedAt,
        preferredLanguage,
        preferredTimezone,
        preferredCurrency,
        preferredColorMode,
        allowAllEmailNotifications,
        allowAllPushNotifications,
        emailOrderConfirmations,
        emailEventUpdatesAndReminders,
        emailCancellationsAndRefunds,
        emailAccountActivity,
        emailReviewRequests,
        emailNewsletterGeneral,
        emailNewEventsInPreferredCategories,
        emailEventsInHomeCity,
        emailSavedEventAlerts,
        emailOrganizerPromotionsFollowed,
        pushOrderConfirmationsAndTickets,
        pushEventUpdatesAndReminders,
        pushCancellationsAndRefunds,
        pushAccountActivity,
        pushNewEventsInPreferredCategories,
        pushEventsInHomeCityNearby,
        pushSavedEventAlerts,
        pushOrganizerPromotionsFollowed,
        pushFlashSalesAndSpecialOffers,
        profileVisibility,
        activitySharing,
        dataProcessingForPersonalization,
        accessibilityHighContrastMode,
        accessibilityReducedMotion,
        accessibilityTextScaleFactor,
        homeCountryCode,
        homeCity,
        marketingConsent,
        notificationPreferencesJson,
      ];
} 