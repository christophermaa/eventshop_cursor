import 'package:intl/intl.dart';

/// Provides utility functions for formatting dates and times.
/// This centralizes date formatting logic, making it easier to maintain consistency.
class DateFormatter {
  DateFormatter._(); // Private constructor

  /// Formats a DateTime object into a string like "MMM d, yyyy" (e.g., "Jun 15, 2024").
  static String formatDateShort(DateTime? date) {
    if (date == null) return 'N/A'; // Or throw an error, or return an empty string
    try {
      return DateFormat('MMM d, yyyy').format(date);
    } catch (e) {
      // Log error or handle gracefully
      // print('Error formatting date: $e');
      return date.toIso8601String().substring(0, 10); // Fallback
    }
  }

  /// Formats a DateTime object into a string like "MMMM d, yyyy" (e.g., "June 15, 2024").
  static String formatDateLong(DateTime? date) {
    if (date == null) return 'N/A';
    try {
      return DateFormat('MMMM d, yyyy').format(date);
    } catch (e) {
      return date.toIso8601String().substring(0, 10);
    }
  }

  /// Formats a DateTime object into a string like "h:mm a" (e.g., "2:30 PM").
  static String formatTime(DateTime? time) {
    if (time == null) return 'N/A';
    try {
      return DateFormat('h:mm a').format(time);
    } catch (e) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}'; // Fallback
    }
  }

  /// Formats a DateTime object into a string like "MMM d, yyyy, h:mm a" (e.g., "Jun 15, 2024, 2:30 PM").
  static String formatDateTimeShort(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    try {
      return DateFormat('MMM d, yyyy, h:mm a').format(dateTime);
    } catch (e) {
      return dateTime.toIso8601String(); // Fallback
    }
  }

  /// Formats a DateTime object into a relative time string (e.g., "2 hours ago", "in 5 minutes").
  /// This is a basic example; for more robust relative time, consider a specialized package
  /// or more complex logic to handle various time differences and localization.
  static String formatRelativeTime(DateTime? dateTime) {
    if (dateTime == null) return 'N/A';
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 5) {
      return 'just now';
    } else if (difference.inMinutes < 1) {
      return '${difference.inSeconds} seconds ago';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inDays < 1) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return formatDateShort(dateTime); // Fallback to short date for older dates
    }
    // Note: This doesn't handle future dates well ("in X time").
    // For future dates, you might need: final difference = dateTime.difference(now);
  }

  // TODO: Add more specific formatting methods as needed by the application,
  // e.g., for event start/end times, durations, or timezone-aware formatting.
  // Consider the default locale and allow passing a locale for internationalization.
} 