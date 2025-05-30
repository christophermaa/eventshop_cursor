/// States for ItineraryBloc
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/itinerary_item_model.dart'; // Corrected import

/// Grouped itinerary structure for the UI
class GroupedItineraryTimeGroup extends Equatable {
  final String label;
  final List<ItineraryItemModel> items;
  const GroupedItineraryTimeGroup({required this.label, required this.items});

  @override
  List<Object?> get props => [label, items];
}

class GroupedItineraryDay extends Equatable {
  final int dayNumber;
  final String? dayTitle;
  final Map<String, List<ItineraryItemModel>> timeGroups; // e.g. {'Morning': [...], 'Afternoon': [...]}
  const GroupedItineraryDay({required this.dayNumber, this.dayTitle, required this.timeGroups});

  @override
  List<Object?> get props => [dayNumber, dayTitle, timeGroups];
}

abstract class ItineraryState extends Equatable {
  const ItineraryState();
  @override
  List<Object?> get props => [];
}

class ItineraryInitial extends ItineraryState {}

class ItineraryLoading extends ItineraryState {}

class ItineraryLoaded extends ItineraryState {
  final List<GroupedItineraryDay> groupedDays;
  const ItineraryLoaded(this.groupedDays);

  @override
  List<Object?> get props => [groupedDays];
}

class ItineraryError extends ItineraryState {
  final String message;
  const ItineraryError(this.message);

  @override
  List<Object?> get props => [message];
}
