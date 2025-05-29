import 'package:flutter/material.dart';
import 'package:eventshop_cursor/shared/models/enum/itinerary_item_type_enum.dart';

/// Utility for mapping itinerary item types to icons for the itinerary tab.
///
/// This class provides a static method to get the appropriate Material icon
/// for a given [ItineraryItemTypeEnum].
class ItineraryIconMapper {
  /// Returns an icon for the given itinerary item type.
  static IconData getIconForItemType(ItineraryItemTypeEnum itemType) {
    switch (itemType) {
      case ItineraryItemTypeEnum.activity:
        return Icons.hiking;
      case ItineraryItemTypeEnum.meal:
        return Icons.restaurant;
      case ItineraryItemTypeEnum.transfer:
        return Icons.directions_car;
      case ItineraryItemTypeEnum.accommodationCheckin:
      case ItineraryItemTypeEnum.accommodationCheckInOut:
      case ItineraryItemTypeEnum.accommodationCheckout:
        return Icons.hotel;
      case ItineraryItemTypeEnum.flight:
        return Icons.flight_takeoff;
      case ItineraryItemTypeEnum.trainJourney:
        return Icons.train;
      case ItineraryItemTypeEnum.boatTrip:
        return Icons.directions_boat;
      case ItineraryItemTypeEnum.guidedTourSlot:
      case ItineraryItemTypeEnum.workshopSession:
        return Icons.school;
      case ItineraryItemTypeEnum.freeTime:
      case ItineraryItemTypeEnum.freeTimeSlot:
        return Icons.self_improvement;
      case ItineraryItemTypeEnum.briefing:
      case ItineraryItemTypeEnum.briefingSession:
        return Icons.info_outline;
      case ItineraryItemTypeEnum.debriefingSession:
        return Icons.assignment_turned_in_outlined;
      case ItineraryItemTypeEnum.customPointOfInterest:
        return Icons.place_outlined;
      case ItineraryItemTypeEnum.transitConnection:
        return Icons.compare_arrows;
      case ItineraryItemTypeEnum.custom:
      case ItineraryItemTypeEnum.other:
      case ItineraryItemTypeEnum.unknown:
        return Icons.event_note;
      default:
        return Icons.event_note;
    }
  }
}
