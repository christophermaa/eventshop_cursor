import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'dart:developer'; // Import for log

import '../../data/event_detail_repository.dart';
import '../../data/models/event_detail_models.dart';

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
    // Temporarily emit mock data instead of fetching from repository
    // IMPORTANT: REMOVE OR COMMENT OUT THIS SECTION FOR PRODUCTION
    // await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
    // emit(EventDetailLoaded(eventDetail: mockEventDetail));

    // Original code to fetch from repository:
    try {
      final eventDetail = await eventDetailRepository.getEventDetails(event.eventId);
      // Log the eventDetail object after successful fetching and mapping
      log('Fetched and mapped event detail: ${eventDetail.toJson()}', name: 'EventDetailBloc');
      emit(EventDetailLoaded(eventDetail: eventDetail));
    } catch (e) {
      log('Error fetching event details: $e', name: 'EventDetailBloc', error: e);
      emit(EventDetailError(message: e.toString()));
    }
  }
} 