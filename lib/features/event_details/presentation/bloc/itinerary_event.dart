/// Events for ItineraryBloc
import 'package:equatable/equatable.dart';
import '../../../../shared/models/event_detail_models.dart';

/// Base class for all itinerary events.
abstract class ItineraryEvent extends Equatable {
  const ItineraryEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load itinerary items for display.
class LoadItinerary extends ItineraryEvent {
  final List<ItineraryItemModel> items;
  const LoadItinerary(this.items);

  @override
  List<Object?> get props => [items];
}
