/// States for ItineraryBloc
import 'package:equatable/equatable.dart';
import '../../../../shared/models/event_detail_models.dart';

/// Grouped itinerary structure for the UI
class GroupedItineraryTimeGroup {
  final String label;
  final List<ItineraryItemModel> items;
  GroupedItineraryTimeGroup({required this.label, required this.items});
}

class GroupedItineraryDay {
  final int dayNumber;
  final String? dayTitle;
  final Map<String, List<ItineraryItemModel>> timeGroups; // e.g. {'Morning': [...], 'Afternoon': [...]}
  GroupedItineraryDay({required this.dayNumber, this.dayTitle, required this.timeGroups});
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
