import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/models/event_filter_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/event_discovery_repository.dart';
import 'package:meta/meta.dart';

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
    emit(state.copyWith(status: EventListStatus.loading, appliedFilters: event.filters, currentPage: 0, events: []));
    await _fetchAndEmitEvents(event.filters, 1, emit, isInitialFetch: true);
  }

  Future<void> _onFetchMoreEvents(
    FetchMoreEvents event,
    Emitter<EventListState> emit,
  ) async {
    if (state.hasReachedMax || state.status == EventListStatus.loadingMore) return;
    emit(state.copyWith(status: EventListStatus.loadingMore));
    await _fetchAndEmitEvents(state.appliedFilters, state.currentPage + 1, emit);
  }

  Future<void> _onRefreshEvents(
    RefreshEvents event,
    Emitter<EventListState> emit,
  ) async {
    emit(state.copyWith(status: EventListStatus.loading, appliedFilters: event.filters, currentPage: 0, events: [], hasReachedMax: false));
    await _fetchAndEmitEvents(event.filters, 1, emit, isInitialFetch: true);
  }

  Future<void> _fetchAndEmitEvents(
    EventFilterModel filters,
    int page,
    Emitter<EventListState> emit, {
    bool isInitialFetch = false,
  }) async {
    final eitherResult = await _eventDiscoveryRepository.fetchEvents(
      filters: filters,
      page: page,
      limit: _eventPageSize,
    );

    eitherResult.fold(
      (failure) {
        emit(state.copyWith(status: EventListStatus.failure, error: failure, clearError: false));
      },
      (newEventModels) {
        final newEvents = newEventModels;
        emit(state.copyWith(
          status: EventListStatus.success,
          events: isInitialFetch ? newEvents : (List.of(state.events)..addAll(newEvents)),
          hasReachedMax: newEvents.length < _eventPageSize,
          currentPage: page,
          appliedFilters: filters,
        ));
      },
    );
  }
} 