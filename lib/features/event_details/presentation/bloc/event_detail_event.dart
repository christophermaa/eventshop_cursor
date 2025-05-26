part of 'event_detail_bloc.dart';

@immutable
abstract class EventDetailEvent extends Equatable {
  const EventDetailEvent();

  @override
  List<Object> get props => [];
}

/// Event to trigger loading the event details.
class LoadEventDetail extends EventDetailEvent {
  final String eventId;

  const LoadEventDetail({required this.eventId});

  @override
  List<Object> get props => [eventId];
} 