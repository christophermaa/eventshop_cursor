part of 'ranked_event_list_bloc.dart';

abstract class RankedEventListEvent extends Equatable {
  const RankedEventListEvent();
  @override
  List<Object?> get props => [];
}

class FetchRankedEvents extends RankedEventListEvent {
  final RankedEventListType? type;
  final int page;
  final int limit;
  const FetchRankedEvents({this.type, this.page = 1, this.limit = 10});

  @override
  List<Object?> get props => [type, page, limit];
} 