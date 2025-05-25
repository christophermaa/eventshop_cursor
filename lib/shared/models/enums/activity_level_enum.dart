/// Defines the activity level of an event or trip.
enum ActivityLevelEnum {
  easy,
  moderate,
  challenging,
  strenuous,
  allLevels; // Represents 'all-levels' from schema

  /// Provides a user-friendly display name for the activity level.
  /// TODO: This should be localized using AppLocalizations.
  String get displayName {
    switch (this) {
      case ActivityLevelEnum.easy:
        return 'Easy';
      case ActivityLevelEnum.moderate:
        return 'Moderate';
      case ActivityLevelEnum.challenging:
        return 'Challenging';
      case ActivityLevelEnum.strenuous:
        return 'Strenuous';
      case ActivityLevelEnum.allLevels:
        return 'All Levels';
      default:
        return 'Unknown';
    }
  }

  /// Creates an [ActivityLevelEnum] from a string value (e.g., from database).
  /// Returns null if the string does not match any known activity level.
  static ActivityLevelEnum? fromString(String? value) {
    if (value == null) return null;
    for (ActivityLevelEnum level in ActivityLevelEnum.values) {
      // Match 'allLevels' to 'all-levels' from schema
      if (level == ActivityLevelEnum.allLevels && value.toLowerCase() == 'all-levels') {
        return level;
      }
      if (level.name.toLowerCase() == value.toLowerCase()) {
        return level;
      }
    }
    return null;
  }
}

/// Extension to get the database-compatible string value for [ActivityLevelEnum].
extension ActivityLevelEnumDbValue on ActivityLevelEnum {
  String get dbValue {
    switch (this) {
      case ActivityLevelEnum.allLevels:
        return 'all-levels';
      // For other cases, the .name (e.g., 'easy', 'moderate') matches the DB value
      default:
        return name;
    }
  }
} 