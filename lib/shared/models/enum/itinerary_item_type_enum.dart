import 'package:json_annotation/json_annotation.dart';


/// Defines the type of an itinerary item.
/// Corresponds to the PostgreSQL ENUM type `public.itinerary_item_type_enum`.
enum ItineraryItemTypeEnum {
  @JsonValue('activity')
  activity,
  @JsonValue('meal')
  meal,
  @JsonValue('transfer')
  transfer,
  @JsonValue('accommodation_checkin')
  accommodationCheckin,
  @JsonValue('accommodation_checkout')
  accommodationCheckout,
  @JsonValue('free_time')
  freeTime,
  @JsonValue('briefing')
  briefing,
  @JsonValue('flight')
  flight,
  @JsonValue('custom')
  custom,
  @JsonValue('accommodation_check_in_out')
  accommodationCheckInOut, // Note: consider if this is distinct enough from separate checkin/checkout
  @JsonValue('train_journey')
  trainJourney,
  @JsonValue('boat_trip')
  boatTrip,
  @JsonValue('guided_tour_slot')
  guidedTourSlot,
  @JsonValue('workshop_session')
  workshopSession,
  @JsonValue('free_time_slot')
  freeTimeSlot,
  @JsonValue('briefing_session')
  briefingSession,
  @JsonValue('debriefing_session')
  debriefingSession,
  @JsonValue('custom_point_of_interest')
  customPointOfInterest,
  @JsonValue('transit_connection')
  transitConnection,
  @JsonValue('other')
  other,
  unknown, // For handling unexpected values from DB
}

class ItineraryItemTypeEnumConverter implements JsonConverter<ItineraryItemTypeEnum, String> {
  const ItineraryItemTypeEnumConverter();

  @override
  ItineraryItemTypeEnum fromJson(String jsonValue) {
    return ItineraryItemTypeEnum.values.firstWhere(
      (e) => e.name == jsonValue || (e.jsonValue != null && e.jsonValue == jsonValue),
      orElse: () {
        // Log a warning for unexpected values
        print('Warning: Unknown ItineraryItemTypeEnum value "$jsonValue" received from API. Defaulting to "unknown".');
        return ItineraryItemTypeEnum.unknown;
      },
    );
  }

  @override
  String toJson(ItineraryItemTypeEnum object) {
    // Find the JsonValue annotation if present, otherwise use the enum value name
    final jsonValue = ItineraryItemTypeEnum.values
        .firstWhere((e) => e == object)
        .jsonValue;
    return jsonValue ?? object.name;
  }
}

// Helper extension to get @JsonValue easily (optional, but makes toJson cleaner)
extension _ItineraryItemTypeEnumJson on ItineraryItemTypeEnum {
  String? get jsonValue {
    switch (this) {
      case ItineraryItemTypeEnum.activity: return 'activity';
      case ItineraryItemTypeEnum.meal: return 'meal';
      case ItineraryItemTypeEnum.transfer: return 'transfer';
      case ItineraryItemTypeEnum.accommodationCheckin: return 'accommodation_checkin';
      case ItineraryItemTypeEnum.accommodationCheckout: return 'accommodation_checkout';
      case ItineraryItemTypeEnum.freeTime: return 'free_time';
      case ItineraryItemTypeEnum.briefing: return 'briefing';
      case ItineraryItemTypeEnum.flight: return 'flight';
      case ItineraryItemTypeEnum.custom: return 'custom';
      case ItineraryItemTypeEnum.accommodationCheckInOut: return 'accommodation_check_in_out';
      case ItineraryItemTypeEnum.trainJourney: return 'train_journey';
      case ItineraryItemTypeEnum.boatTrip: return 'boat_trip';
      case ItineraryItemTypeEnum.guidedTourSlot: return 'guided_tour_slot';
      case ItineraryItemTypeEnum.workshopSession: return 'workshop_session';
      case ItineraryItemTypeEnum.freeTimeSlot: return 'free_time_slot';
      case ItineraryItemTypeEnum.briefingSession: return 'briefing_session';
      case ItineraryItemTypeEnum.debriefingSession: return 'debriefing_session';
      case ItineraryItemTypeEnum.customPointOfInterest: return 'custom_point_of_interest';
      case ItineraryItemTypeEnum.transitConnection: return 'transit_connection';
      case ItineraryItemTypeEnum.other: return 'other';
      case ItineraryItemTypeEnum.unknown: return 'unknown'; // Or handle as error
      // No default needed as all enum values are covered.
    }
  }
}
