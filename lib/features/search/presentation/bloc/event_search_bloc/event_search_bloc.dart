import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show immutable;

import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/features/search/data/models/event_filter_model.dart';
import 'package:eventshop_cursor/features/search/data/repositories/event_search_repository.dart';

part 'event_search_event.dart';
part 'event_search_state.dart';

const int _searchPageSize = 10;

/// {@template event_search_bloc}
/// Manages the state for searching and displaying a list of events,
/// including pagination, search terms, and filtering based on [EventFilterModel].
///
/// Interacts with [EventSearchRepository] to retrieve event data.
/// {@endtemplate}
class EventSearchBloc extends Bloc<EventSearchEvent, EventSearchState> {
  final EventSearchRepository _eventSearchRepository;

  /// {@macro event_search_bloc}
  EventSearchBloc({required EventSearchRepository eventSearchRepository})
      : _eventSearchRepository = eventSearchRepository,
        super(const EventSearchState()) {
    on<SearchInitialEvents>(_onSearchInitialEvents);
    on<SearchMoreEvents>(_onSearchMoreEvents);
    on<RefreshSearchedEvents>(_onRefreshSearchedEvents);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onSearchInitialEvents(
    SearchInitialEvents event,
    Emitter<EventSearchState> emit,
  ) async {
    if (event.searchTerm == null) {
      emit(state.copyWith(status: EventSearchStatus.initial, events: [], appliedSearchTerm: null, currentPage: 0, hasReachedMax: false, clearError: true));
      return;
    }
    emit(state.copyWith(status: EventSearchStatus.loading, appliedFilters: event.filters, appliedSearchTerm: event.searchTerm, currentPage: 0, events: []));
    await _fetchAndEmitSearchedEvents(event.searchTerm ?? '', event.filters, 1, emit, isInitialFetch: true);
  }

  Future<void> _onSearchMoreEvents(
    SearchMoreEvents event,
    Emitter<EventSearchState> emit,
  ) async {
    if (state.hasReachedMax || state.status == EventSearchStatus.loadingMore) return;
    emit(state.copyWith(status: EventSearchStatus.loadingMore));
    await _fetchAndEmitSearchedEvents(state.appliedSearchTerm ?? '', state.appliedFilters, state.currentPage + 1, emit);
  }

  Future<void> _onRefreshSearchedEvents(
    RefreshSearchedEvents event,
    Emitter<EventSearchState> emit,
  ) async {
    if (event.searchTerm == null) {
      emit(state.copyWith(status: EventSearchStatus.initial, events: [], appliedSearchTerm: null, currentPage: 0, hasReachedMax: false, clearError: true));
      return;
    }
    emit(state.copyWith(status: EventSearchStatus.loading, appliedFilters: event.filters, appliedSearchTerm: event.searchTerm, currentPage: 0, events: [], hasReachedMax: false));
    await _fetchAndEmitSearchedEvents(event.searchTerm ?? '', event.filters, 1, emit, isInitialFetch: true);
  }

  void _onClearSearch(ClearSearch event, Emitter<EventSearchState> emit) {
    emit(const EventSearchState(status: EventSearchStatus.initial, appliedSearchTerm: null));
  }

  Future<void> _fetchAndEmitSearchedEvents(
    String searchTerm,
    EventFilterModel filters,
    int page,
    Emitter<EventSearchState> emit, {
    bool isInitialFetch = false,
  }) async {
    final eitherResult = await _eventSearchRepository.searchEvents(
      searchTerm: searchTerm,
      filters: filters,
      page: page,
      limit: _searchPageSize,
    );

    eitherResult.fold(
      (failure) {
        emit(state.copyWith(status: EventSearchStatus.failure, error: failure));
      },
      (newEventModels) {
        final newEvents = newEventModels;
        emit(state.copyWith(
          status: EventSearchStatus.success,
          events: isInitialFetch ? newEvents : (List.of(state.events)..addAll(newEvents)),
          hasReachedMax: newEvents.length < _searchPageSize,
          currentPage: page,
          appliedFilters: filters,
          appliedSearchTerm: searchTerm,
        ));
      },
    );
  }
} 