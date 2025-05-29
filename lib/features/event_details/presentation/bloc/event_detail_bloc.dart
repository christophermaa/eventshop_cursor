import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
// import 'dart:developer'; // Import for log - Removed as unused

import '../../data/event_detail_repository.dart';
import '../../../../shared/models/event_detail_models.dart';

part 'event_detail_event.dart';
part 'event_detail_state.dart';

/// BLoC for managing the state of the event details page.
class EventDetailBloc extends Bloc<EventDetailEvent, EventDetailState> {
  final EventDetailRepository eventDetailRepository;

  EventDetailBloc({required this.eventDetailRepository}) : super(EventDetailInitial()) {
    on<LoadEventDetail>(_onLoadEventDetail);
  }

  /// Handles the LoadEventDetail event.
  Future<void> _onLoadEventDetail(
    LoadEventDetail event,
    Emitter<EventDetailState> emit,
  ) async {
    emit(EventDetailLoading());
    try {
      final eventDetail = await eventDetailRepository.getEventDetailBySlug(event.eventSlug);

      if (eventDetail != null) {
        emit(EventDetailLoaded(eventDetail: eventDetail));
      } else {
        emit(const EventDetailError(message: 'Event not found.'));
      }
    } catch (e, stackTrace) {
      print('Error loading event details: $e\n$stackTrace'); // Basic logging
      emit(EventDetailError(message: 'Failed to load event details: ${e.toString()}'));
    }
  }
}