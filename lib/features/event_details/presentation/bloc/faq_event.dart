part of 'faq_bloc.dart';

/// Events for FAQ BLoC
abstract class FaqEvent extends Equatable {
  const FaqEvent();
  @override
  List<Object?> get props => [];
}

/// Triggers FAQ loading for a given event ID
class FaqRequested extends FaqEvent {
  final String eventId;
  const FaqRequested(this.eventId);

  @override
  List<Object?> get props => [eventId];
}
