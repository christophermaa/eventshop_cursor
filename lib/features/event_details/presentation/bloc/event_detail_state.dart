part of 'event_detail_bloc.dart';

@immutable
abstract class EventDetailState extends Equatable {
  const EventDetailState();

  @override
  List<Object> get props => [];
}

/// Initial state of the EventDetailBloc.
class EventDetailInitial extends EventDetailState {}

/// State when the event details are being loaded.
class EventDetailLoading extends EventDetailState {}

/// State when the event details are successfully loaded.
class EventDetailLoaded extends EventDetailState {
  final FullEventDetailModel eventDetail;

  const EventDetailLoaded({required this.eventDetail});

  @override
  List<Object> get props => [eventDetail];
}

/// State when there is an error loading event details.
class EventDetailError extends EventDetailState {
  final String message;

  const EventDetailError({required this.message});

  @override
  List<Object> get props => [message];
} 