part of 'event_detail_bloc.dart';

@immutable
abstract class EventDetailState extends Equatable {
  const EventDetailState();

  @override
  List<Object?> get props => [];
}

/// Initial state of the EventDetailBloc.
class EventDetailInitial extends EventDetailState {}

/// State when the event details are being loaded.
class EventDetailLoading extends EventDetailState {}

/// State indicating that event details have been successfully loaded.
class EventDetailLoaded extends EventDetailState {
  /// The loaded event details.
  final EventModel eventDetail;
  /// The loaded trip details, if applicable.
  final TripDetailsModel? tripDetails;

  const EventDetailLoaded({required this.eventDetail, this.tripDetails});

  @override
  List<Object?> get props => [eventDetail, tripDetails];
}

/// State when there is an error loading event details.
class EventDetailError extends EventDetailState {
  final String message;

  const EventDetailError({required this.message});

  @override
  List<Object> get props => [message];
} 