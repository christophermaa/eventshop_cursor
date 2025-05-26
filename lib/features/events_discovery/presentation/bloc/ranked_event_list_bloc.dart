import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/features/events_discovery/data/repositories/event_discovery_repository.dart';
import 'package:eventshop_cursor/core/error_handling/app_exception.dart';

part 'ranked_event_list_event.dart';
part 'ranked_event_list_state.dart';

/// BLoC for fetching and managing a ranked/sorted list of events.
class RankedEventListBloc extends Bloc<RankedEventListEvent, RankedEventListState> {
  final EventDiscoveryRepository repository;

  RankedEventListBloc({required this.repository}) : super(RankedEventListInitial()) {
    on<FetchRankedEvents>(_onFetchRankedEvents);
  }

  Future<void> _onFetchRankedEvents(
    FetchRankedEvents event,
    Emitter<RankedEventListState> emit,
  ) async {
    emit(RankedEventListLoading());
    final result = await repository.fetchRankedEvents(
      type: event.type,
      page: event.page,
      limit: event.limit,
    );
    result.fold(
      (failure) => emit(RankedEventListFailure(failure)),
      (events) => emit(RankedEventListSuccess(events)),
    );
  }
} 