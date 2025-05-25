import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_filter_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/event_discovery_repository.dart'; // Will be created

part 'event_list_event.dart';
part 'event_list_state.dart';

const int _eventPageSize = 20; // Number of events to fetch per page

/// {@template event_list_bloc}
/// Manages the state for fetching and displaying a list of events,
/// including pagination and filtering based on [EventFilterModel].
///
/// Interacts with [EventDiscoveryRepository] to retrieve event data.
/// {@endtemplate}
class EventListBloc extends Bloc<EventListEvent, EventListState> {
  final EventDiscoveryRepository _eventDiscoveryRepository;

  /// {@macro event_list_bloc}
  EventListBloc({required EventDiscoveryRepository eventDiscoveryRepository})
      : _eventDiscoveryRepository = eventDiscoveryRepository,
        super(const EventListState()) {
    on<FetchInitialEvents>(_onFetchInitialEvents);
    on<FetchMoreEvents>(_onFetchMoreEvents);
    on<RefreshEvents>(_onRefreshEvents);
  }

  Future<void> _onFetchInitialEvents(
    FetchInitialEvents event,
    Emitter<EventListState> emit,
  ) async {
    emit(state.copyWith(status: EventListStatus.loading, appliedFilters: event.filters, events: [], currentPage: 0, hasReachedMax: false, clearError: true));
    try {
      final result = await _eventDiscoveryRepository.fetchEvents(
        filters: event.filters,
        page: 1, // First page
        limit: _eventPageSize,
      );
      result.fold(
        (failure) => emit(state.copyWith(status: EventListStatus.failure, error: failure)),
        (events) => emit(state.copyWith(
          status: EventListStatus.success,
          events: events,
          currentPage: 1,
          hasReachedMax: events.length < _eventPageSize,
        )),
      );
    } catch (e) {
      emit(state.copyWith(status: EventListStatus.failure, error: AppException(e.toString())));
    }
  }

  Future<void> _onFetchMoreEvents(
    FetchMoreEvents event,
    Emitter<EventListState> emit,
  ) async {
    if (state.hasReachedMax || state.status == EventListStatus.loadingMore) return;

    emit(state.copyWith(status: EventListStatus.loadingMore));
    final nextPage = state.currentPage + 1;

    try {
      final result = await _eventDiscoveryRepository.fetchEvents(
        filters: state.appliedFilters,
        page: nextPage,
        limit: _eventPageSize,
      );
      result.fold(
        (failure) => emit(state.copyWith(status: EventListStatus.failure, error: failure)),
        (newEvents) {
          if (newEvents.isEmpty) {
            emit(state.copyWith(status: EventListStatus.success, hasReachedMax: true));
          } else {
            emit(state.copyWith(
              status: EventListStatus.success,
              events: List.of(state.events)..addAll(newEvents),
              currentPage: nextPage,
              hasReachedMax: newEvents.length < _eventPageSize,
            ));
          }
        },
      );
    } catch (e) {
      emit(state.copyWith(status: EventListStatus.failure, error: AppException(e.toString())));
    }
  }

  Future<void> _onRefreshEvents(
    RefreshEvents event,
    Emitter<EventListState> emit,
  ) async {
    // Similar to FetchInitialEvents, but ensures a clean slate.
    // It re-applies the provided filters for the refresh.
    emit(const EventListState().copyWith(status: EventListStatus.loading, appliedFilters: event.filters, clearError: true));
    try {
      final result = await _eventDiscoveryRepository.fetchEvents(
        filters: event.filters,
        page: 1,
        limit: _eventPageSize,
      );
      result.fold(
        (failure) => emit(state.copyWith(status: EventListStatus.failure, error: failure, appliedFilters: event.filters)),
        (events) => emit(state.copyWith(
          status: EventListStatus.success,
          events: events,
          currentPage: 1,
          hasReachedMax: events.length < _eventPageSize,
          appliedFilters: event.filters, // Ensure applied filters are set correctly on refresh
        )),
      );
    } catch (e) {
      emit(state.copyWith(status: EventListStatus.failure, error: AppException(e.toString()), appliedFilters: event.filters));
    }
  }
} 