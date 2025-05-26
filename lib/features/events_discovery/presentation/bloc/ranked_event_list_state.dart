part of 'ranked_event_list_bloc.dart';

abstract class RankedEventListState extends Equatable {
  const RankedEventListState();
  @override
  List<Object?> get props => [];
}

class RankedEventListInitial extends RankedEventListState {}
class RankedEventListLoading extends RankedEventListState {}
class RankedEventListSuccess extends RankedEventListState {
  final List<EventModel> events;
  const RankedEventListSuccess(this.events);
  @override
  List<Object?> get props => [events];
}
class RankedEventListFailure extends RankedEventListState {
  final AppException error;
  const RankedEventListFailure(this.error);
  @override
  List<Object?> get props => [error];
} 