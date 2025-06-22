// lib/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_event.dart
part of 'ticket_config_bloc.dart';

abstract class TicketConfigEvent extends Equatable {
  const TicketConfigEvent();

  @override
  List<Object?> get props => [];
}

/// Resets the ticket configuration state to initial.
class ResetTicketConfig extends TicketConfigEvent {
  const ResetTicketConfig();
}

/// Starts the ticket configuration flow with a base product and the number of tickets.
class InitializeTicketConfiguration extends TicketConfigEvent {
  final ProductModel baseProduct;
  final int numberOfTickets;

  const InitializeTicketConfiguration({
    required this.baseProduct,
    this.numberOfTickets = 1,
  });

  @override
  List<Object?> get props => [baseProduct, numberOfTickets];
}

/// Starts the ticket configuration flow for editing an existing ticket.
class InitializeTicketConfigurationForEdit extends TicketConfigEvent {
  final ClientCartItem itemToEdit;

  const InitializeTicketConfigurationForEdit({
    required this.itemToEdit,
  });

  @override
  List<Object> get props => [itemToEdit];
}

/// Moves to configure the next ticket instance.
class NextAttendeeRequested extends TicketConfigEvent {
  const NextAttendeeRequested();
}

/// Moves to configure the previous ticket instance.
class PreviousAttendeeRequested extends TicketConfigEvent {
  const PreviousAttendeeRequested();
}

/// Updates the attendee name for the current ticket configuration.
class AttendeeNameChanged extends TicketConfigEvent {
  final String name;

  const AttendeeNameChanged({required this.name});

  @override
  List<Object?> get props => [name];
}

/// Updates the base product/tier for the current ticket configuration.
class TicketTierSelected extends TicketConfigEvent {
  final ProductModel selectedTierProduct;

  const TicketTierSelected({required this.selectedTierProduct});

  @override
  List<Object?> get props => [selectedTierProduct];
}

/// Adds an addon to the current ticket configuration.
class AddonAddedToCurrentTicket extends TicketConfigEvent {
  final ClientSelectedAddon addon;

  const AddonAddedToCurrentTicket({required this.addon});

  @override
  List<Object?> get props => [addon];
}

/// Removes an addon from the current ticket configuration by its product ID.
class AddonRemovedFromCurrentTicket extends TicketConfigEvent {
  final String addonProductId;

  const AddonRemovedFromCurrentTicket({required this.addonProductId});

  @override
  List<Object?> get props => [addonProductId];
}

/// Notifies the BLoC that the user has swiped to a different ticket page.
class TicketPageChanged extends TicketConfigEvent {
  final int pageIndex;

  const TicketPageChanged({required this.pageIndex});

  @override
  List<Object?> get props => [pageIndex];
}

/// Changes the quantity of an existing addon for the current ticket configuration.
class AddonQuantityChangedForCurrentTicket extends TicketConfigEvent {
  final String addonProductId;
  final int newQuantity;

  const AddonQuantityChangedForCurrentTicket({
    required this.addonProductId,
    required this.newQuantity,
  });

  @override
  List<Object?> get props => [addonProductId, newQuantity];
}

/// Marks the current ticket's configuration as complete.
class FinalizeCurrentTicketConfiguration extends TicketConfigEvent {
  const FinalizeCurrentTicketConfiguration();
}

/// Signals to take all finalized ClientCartItems and add them to the main CartBloc.
class SubmitAllConfiguredTicketsToCart extends TicketConfigEvent {
  const SubmitAllConfiguredTicketsToCart();
}

/// Signals that the current ticket configuration (in editing mode) is ready to be submitted for an update.
class SubmitTicketConfigurationForUpdate extends TicketConfigEvent {
  const SubmitTicketConfigurationForUpdate();
}
