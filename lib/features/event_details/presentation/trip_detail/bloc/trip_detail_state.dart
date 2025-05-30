part of 'trip_detail_bloc.dart';

/// Base class for all states related to trip details.
abstract class TripDetailState extends Equatable {
  const TripDetailState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any trip details are loaded.
class TripDetailInitial extends TripDetailState {}

/// State indicating that trip details are currently being loaded.
class TripDetailLoading extends TripDetailState {}

/// State representing successfully loaded trip details.
class TripDetailLoaded extends TripDetailState {
  final TripDetailsModel tripDetails;
  final EventModel eventModel; // To provide context for the trip info tab

  const TripDetailLoaded({required this.tripDetails, required this.eventModel});

  @override
  List<Object?> get props => [tripDetails, eventModel];
}

/// State representing an error that occurred while loading trip details.
class TripDetailError extends TripDetailState {
  final String message;

  const TripDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}
