/// Defines the type of tour.
enum TourType {
  guided,
  selfGuided,
  adventure,
  cultural,
  ecoTour,
  sightseeing,
  culinary,
  wellness,
  multiDayHike,
  cityBreak,
  other,
  unknown;

  String get displayName {
    switch (this) {
      case TourType.guided:
        return 'Guided Tour';
      case TourType.selfGuided:
        return 'Self-Guided';
      case TourType.adventure:
        return 'Adventure';
      case TourType.cultural:
        return 'Cultural';
      case TourType.ecoTour:
        return 'Eco Tour';
      case TourType.sightseeing:
        return 'Sightseeing';
      case TourType.culinary:
        return 'Culinary';
      case TourType.wellness:
        return 'Wellness';
      case TourType.multiDayHike:
        return 'Multi-Day Hike';
      case TourType.cityBreak:
        return 'City Break';
      case TourType.other:
        return 'Other';
      case TourType.unknown:
        return 'Not Specified';
    }
  }

  static TourType fromString(String? value) {
    if (value == null) return TourType.unknown;
    for (TourType type in TourType.values) {
      if (type.name.toLowerCase() == value.toLowerCase().replaceAll('-', '')) {
        return type;
      }
    }
    // A more direct mapping for names that include hyphens in DB but not in enum.
    // This can be expanded if more such cases exist.
    if (value.toLowerCase() == 'self-guided') return TourType.selfGuided;
    if (value.toLowerCase() == 'eco-tour') return TourType.ecoTour;
    if (value.toLowerCase() == 'multi-day-hike') return TourType.multiDayHike;
    if (value.toLowerCase() == 'city-break') return TourType.cityBreak;
    return TourType.unknown;
  }

  String toJson() {
    // Convert back to DB representation if needed, e.g., multiDayHike -> multi-day-hike
    switch (this) {
      case TourType.selfGuided:
        return 'self-guided';
      case TourType.ecoTour:
        return 'eco-tour';
      case TourType.multiDayHike:
        return 'multi-day-hike';
      case TourType.cityBreak:
        return 'city-break';
      default:
        return name;
    }
  }
}

/// Defines the activity level of a trip.
enum ActivityLevel {
  easy,
  moderate,
  challenging,
  strenuous,
  allLevels,
  unknown;

  String get displayName {
    switch (this) {
      case ActivityLevel.easy:
        return 'Easy';
      case ActivityLevel.moderate:
        return 'Moderate';
      case ActivityLevel.challenging:
        return 'Challenging';
      case ActivityLevel.strenuous:
        return 'Strenuous';
      case ActivityLevel.allLevels:
        return 'Suitable for All Levels';
      case ActivityLevel.unknown:
        return 'Not Specified';
    }
  }

  static ActivityLevel fromString(String? value) {
    if (value == null) return ActivityLevel.unknown;
    for (ActivityLevel level in ActivityLevel.values) {
      if (level.name.toLowerCase() == value.toLowerCase().replaceAll('-', '')) {
        return level;
      }
    }
    if (value.toLowerCase() == 'all-levels') return ActivityLevel.allLevels;
    return ActivityLevel.unknown;
  }

  String toJson() {
     switch (this) {
      case ActivityLevel.allLevels:
        return 'all-levels';
      default:
        return name;
    }
  }
}
