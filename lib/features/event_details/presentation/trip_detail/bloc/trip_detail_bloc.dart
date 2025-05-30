import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/shared/models/trip_details_model.dart';
import 'package:eventshop_cursor/features/event_details/data/repositories/event_detail_repository.dart';

part 'trip_detail_event.dart';
part 'trip_detail_state.dart';

/// BLoC for managing the state of trip-specific details within the event context.
class TripDetailBloc extends Bloc<TripDetailEvent, TripDetailState> {
  final EventDetailRepository eventDetailRepository;

  TripDetailBloc({required this.eventDetailRepository}) : super(TripDetailInitial()) {
    on<LoadTripDetails>(_onLoadTripDetails);
  }

  Future<void> _onLoadTripDetails(
    LoadTripDetails event,
    Emitter<TripDetailState> emit,
  ) async {
    emit(TripDetailLoading());
    try {
      // Fetch the main EventModel first.
      final EventModel? eventModel = await eventDetailRepository.getEventDetailById(event.eventId);

      if (eventModel == null) {
        emit(const TripDetailError(message: 'Event not found.'));
        return;
      }

      // Check if the event is a trip type.
      if (eventModel.eventType?.toLowerCase() == 'trip') {
        // Fetch TripDetailsModel separately.
        final TripDetailsModel? tripDetails = await eventDetailRepository.fetchTripDetailsForEvent(event.eventId);

        if (tripDetails != null) {
          emit(TripDetailLoaded(tripDetails: tripDetails, eventModel: eventModel));
        } else {
          // It's a trip event, but no specific trip details were found.
          emit(const TripDetailError(message: 'Trip details not found for this trip event.'));
        }
      } else {
        // This event is not a trip type.
        emit(const TripDetailError(message: 'This event is not a trip.'));
      }
    } catch (e, stackTrace) {
      print('Error loading trip details in TripDetailBloc: $e\n$stackTrace');
      emit(TripDetailError(message: 'Failed to load trip details: ${e.toString()}'));
    }
  }
}
