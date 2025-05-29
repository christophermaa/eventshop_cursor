import 'package:json_annotation/json_annotation.dart';

/// Defines the type of tour an event might be.
enum TourTypeEnum {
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
  other;

  /// Provides a user-friendly display name for the tour type.
  /// TODO: This should be localized using AppLocalizations.
  String get displayName {
    switch (this) {
      case TourTypeEnum.guided:
        return 'Guided';
      case TourTypeEnum.selfGuided:
        return 'Self-Guided';
      case TourTypeEnum.adventure:
        return 'Adventure';
      case TourTypeEnum.cultural:
        return 'Cultural';
      case TourTypeEnum.ecoTour:
        return 'Eco Tour';
      case TourTypeEnum.sightseeing:
        return 'Sightseeing';
      case TourTypeEnum.culinary:
        return 'Culinary';
      case TourTypeEnum.wellness:
        return 'Wellness';
      case TourTypeEnum.multiDayHike:
        return 'Multi-Day Hike';
      case TourTypeEnum.cityBreak:
        return 'City Break';
      case TourTypeEnum.other:
        return 'Other';
      // No default needed as all enum cases are covered.
    }
  }

  /// Creates a [TourTypeEnum] from a string value (e.g., from database).
  /// Returns null if the string does not match any known tour type.
  static TourTypeEnum? fromString(String? value) {
    if (value == null) return null;
    for (TourTypeEnum type in TourTypeEnum.values) {
      if (type.name.toLowerCase() == value.toLowerCase().replaceAll('-', '')) {
        return type;
      }
    }
    // Handle specific case for self-guided and multi-day-hike from schema
    if (value.toLowerCase() == 'self-guided') return TourTypeEnum.selfGuided;
    if (value.toLowerCase() == 'multi-day-hike') return TourTypeEnum.multiDayHike;
    if (value.toLowerCase() == 'eco-tour') return TourTypeEnum.ecoTour;
    if (value.toLowerCase() == 'city-break') return TourTypeEnum.cityBreak;
    return null;
  }
}

/// Extension to get the database-compatible string value for [TourTypeEnum].
extension TourTypeEnumDbValue on TourTypeEnum {
  String get dbValue {
    switch (this) {
      case TourTypeEnum.selfGuided:
        return 'self-guided';
      case TourTypeEnum.ecoTour:
        return 'eco-tour';
      case TourTypeEnum.multiDayHike:
        return 'multi-day-hike';
      case TourTypeEnum.cityBreak:
        return 'city-break';
      // For other cases, the .name (e.g., 'guided', 'adventure') matches the DB value
      default:
        return name;
    }
  }
}

/// JsonConverter for [TourTypeEnum] for use with json_serializable.
class TourTypeEnumConverter implements JsonConverter<TourTypeEnum, String> {
  const TourTypeEnumConverter();

  @override
  TourTypeEnum fromJson(String json) {
    return TourTypeEnum.fromString(json) ?? TourTypeEnum.other;
  }

  @override
  String toJson(TourTypeEnum object) {
    return object.dbValue;
  }
}

/// Nullable JsonConverter for [TourTypeEnum?] for use with json_serializable.
class NullableTourTypeEnumConverter implements JsonConverter<TourTypeEnum?, String?> {
  const NullableTourTypeEnumConverter();

  @override
  TourTypeEnum? fromJson(String? json) {
    if (json == null) return null;
    return TourTypeEnum.fromString(json);
  }

  @override
  String? toJson(TourTypeEnum? object) {
    return object?.dbValue;
  }
}