/// Events for ItineraryBloc
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/itinerary_item_model.dart'; // Corrected import

/// Base class for all itinerary events.
abstract class ItineraryEvent extends Equatable {
  const ItineraryEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger fetching itinerary items for a given event ID.
class FetchItineraryByEventId extends ItineraryEvent {
  final String eventId;

  const FetchItineraryByEventId(this.eventId);

  @override
  List<Object?> get props => [eventId];
}

/// Event to process already fetched itinerary items.
class ProcessFetchedItineraryItems extends ItineraryEvent {
  final List<ItineraryItemModel> items;

  const ProcessFetchedItineraryItems(this.items);

  @override
  List<Object?> get props => [items];
}
