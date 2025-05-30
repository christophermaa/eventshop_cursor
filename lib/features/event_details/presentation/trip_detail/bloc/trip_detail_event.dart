part of 'trip_detail_bloc.dart';

/// Base class for all events related to trip details.
abstract class TripDetailEvent extends Equatable {
  const TripDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load trip details, typically using an event ID.
class LoadTripDetails extends TripDetailEvent {
  final String eventId;
  // Potentially, you might pass the full EventModel if it's already loaded
  // and TripDetailsModel is a part of it or fetched separately.

  const LoadTripDetails({required this.eventId});

  @override
  List<Object?> get props => [eventId];
}
