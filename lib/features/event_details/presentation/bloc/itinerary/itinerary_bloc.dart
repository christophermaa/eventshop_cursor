/// BLoC for handling itinerary grouping and state
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:eventshop_cursor/core/error_handling/app_exception.dart';
import 'package:eventshop_cursor/features/event_details/data/repositories/itinerary_repository.dart';
import 'package:eventshop_cursor/shared/models/itinerary_item_model.dart';
import 'itinerary_event.dart';
import 'itinerary_state.dart';

class ItineraryBloc extends Bloc<ItineraryEvent, ItineraryState> {
  final ItineraryRepository _itineraryRepository;

  ItineraryBloc({required ItineraryRepository itineraryRepository})
      : _itineraryRepository = itineraryRepository,
        super(ItineraryInitial()) {
    on<FetchItineraryByEventId>(_onFetchItineraryByEventId);
    on<ProcessFetchedItineraryItems>(_onInternalProcessItineraryItems);
  }

  Future<void> _onFetchItineraryByEventId(
    FetchItineraryByEventId event,
    Emitter<ItineraryState> emit,
  ) async {
    emit(ItineraryLoading());
    try {
      final items = await _itineraryRepository.fetchItineraryItems(event.eventId);
      add(ProcessFetchedItineraryItems(items));
    } on AppException catch (e) {
      emit(ItineraryError('Failed to load itinerary: ${e.message}'));
    } catch (e) {
      emit(ItineraryError('An unexpected error occurred while fetching itinerary: $e'));
    }
  }

  void _onInternalProcessItineraryItems(ProcessFetchedItineraryItems event, Emitter<ItineraryState> emit) {
    emit(ItineraryLoading());
    try {
      final grouped = _groupByDayAndTime(event.items);
      emit(ItineraryLoaded(grouped));
    } catch (e) {
      emit(ItineraryError('Failed to group itinerary: $e'));
    }
  }

  List<GroupedItineraryDay> _groupByDayAndTime(List<ItineraryItemModel> items) {
    // Sort by dayNumber, then startTime
    final sorted = List<ItineraryItemModel>.from(items)
      ..sort((a, b) {
        final dayCmp = (a.dayNumber ?? 0).compareTo(b.dayNumber ?? 0);
        if (dayCmp != 0) return dayCmp;

        // startTime is DateTime?, handle nulls for comparison
        if (a.startTime == null && b.startTime == null) return 0;
        if (a.startTime == null) return -1; // Nulls first
        if (b.startTime == null) return 1;  // Nulls first
        return a.startTime!.compareTo(b.startTime!);
      });
    
    final Map<int, List<ItineraryItemModel>> byDay = {};
    for (final item in sorted) {
      final day = item.dayNumber ?? 1;
      byDay.putIfAbsent(day, () => []).add(item);
    }
    
    final List<GroupedItineraryDay> groupedDays = [];
    byDay.forEach((day, dayItems) {
      final Map<String, List<ItineraryItemModel>> timeGroups = {
        'Morning': [],
        'Afternoon': [],
        'Evening': [],
        'Night': [],
      };
      for (final item in dayItems) {
        String? startTimeString;
        // Assuming item.startTime is DateTime? as per lint error d496c7df-e28a-4a9e-82d8-eab87297ff3c
        // If it's already a String 'HH:mm', this formatting is not needed and the model type should be checked.
        if (item.startTime is DateTime) {
          startTimeString = DateFormat('HH:mm').format(item.startTime as DateTime);
        } else if (item.startTime is String) {
          startTimeString = item.startTime as String; // Already a string
        }
        final timeLabel = _getTimeOfDayLabel(startTimeString);
        timeGroups[timeLabel]?.add(item);
      }
      groupedDays.add(GroupedItineraryDay(
        dayNumber: day,
        dayTitle: null, // Optionally set from data if available
        timeGroups: timeGroups..removeWhere((k, v) => v.isEmpty),
      ));
    });
    groupedDays.sort((a, b) => a.dayNumber.compareTo(b.dayNumber));
    return groupedDays;
  }

  String _getTimeOfDayLabel(String? startTime) {
    if (startTime == null || startTime.isEmpty) return 'Morning';
    try {
      final t = DateFormat('HH:mm').parse(startTime);
      final hour = t.hour;
      if (hour < 12) return 'Morning';
      if (hour < 17) return 'Afternoon';
      if (hour < 21) return 'Evening';
      return 'Night';
    } catch (_) {
      return 'Morning';
    }
  }
}
