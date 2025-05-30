import 'package:equatable/equatable.dart';

/// Events for ProductBloc.
abstract class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched to load products for a specific event.
class LoadProductsRequested extends ProductEvent {
  final String eventId;

  const LoadProductsRequested(this.eventId);

  @override
  List<Object?> get props => [eventId];
}
