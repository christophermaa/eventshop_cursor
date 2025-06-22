// lib/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart
library ticket_config_bloc;

import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:uuid/uuid.dart';

// Models - Adjust paths if your project structure is different
// These imports were previously in the event/state files and are moved here.
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_selected_addon_model.dart';
import 'package:eventshop_cursor/features/booking/data/repositories/ticket_config_repository.dart';
// import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart'; // Removed unused import

part 'ticket_config_event.dart';
part 'ticket_config_state.dart';

class TicketConfigBloc extends Bloc<TicketConfigEvent, TicketConfigState> {
  final TicketConfigRepository _repository;
  final Uuid _uuid = const Uuid();

  TicketConfigBloc({required TicketConfigRepository repository})
      : _repository = repository,
        super(TicketConfigState.initial()) {
    on<InitializeTicketConfiguration>(_onInitializeTicketConfiguration);
    on<InitializeTicketConfigurationForEdit>(_onInitializeTicketConfigurationForEdit);
    on<NextAttendeeRequested>(_onNextAttendeeRequested);
    on<PreviousAttendeeRequested>(_onPreviousAttendeeRequested);
    on<AttendeeNameChanged>(_onAttendeeNameChanged);
    on<TicketTierSelected>(_onTicketTierSelected);
    on<AddonAddedToCurrentTicket>(_onAddonAddedToCurrentTicket);
    on<AddonRemovedFromCurrentTicket>(_onAddonRemovedFromCurrentTicket);
    on<AddonQuantityChangedForCurrentTicket>(_onAddonQuantityChangedForCurrentTicket);
    on<FinalizeCurrentTicketConfiguration>(_onFinalizeCurrentTicketConfiguration);
    on<SubmitAllConfiguredTicketsToCart>(_onSubmitAllConfiguredTicketsToCart);
    on<SubmitTicketConfigurationForUpdate>(_onSubmitTicketConfigurationForUpdate);
    on<TicketPageChanged>(_onTicketPageChanged);
    on<ResetTicketConfig>((event, emit) {
      emit(TicketConfigState.initial());
    });
  }

  void _onTicketPageChanged(
    TicketPageChanged event,
    Emitter<TicketConfigState> emit,
  ) {
    if (event.pageIndex >= 0 && event.pageIndex < state.configuredTickets.length) {
      emit(state.copyWith(currentTicketIndex: event.pageIndex));
    }
  }

  Future<void> _onInitializeTicketConfiguration(
    InitializeTicketConfiguration event,
    Emitter<TicketConfigState> emit,
  ) async {
    emit(state.copyWith(
        status: TicketConfigStatus.configuring,
        baseEventProduct: event.baseProduct,
        totalTicketsToConfigure: event.numberOfTickets,
        currentTicketIndex: 0));

    if (event.baseProduct.eventId == null) {
      emit(state.copyWith(
          status: TicketConfigStatus.error,
          errorMessage: 'Cannot configure tickets: The product is not associated with an event.'));
      return;
    }

    final initialTickets = List.generate(
      event.numberOfTickets,
      (index) => ClientCartItem(
        id: _uuid.v4(),
        baseProductId: event.baseProduct.id,
        baseProductName: event.baseProduct.name,
        baseProductPriceCents: event.baseProduct.unitPriceCents,
        attendeeName: 'Attendee ${index + 1}',
        quantity: 1,
        selectedAddons: [],
        customFormData: {},
        unitPriceAtAddCents: event.baseProduct.unitPriceCents,
        parentEventProductId: event.baseProduct.id,
        eventId: event.baseProduct.eventId,
      ),
    );

    try {
      final results = await Future.wait([
        _repository.fetchEventById(event.baseProduct.eventId!),
        _repository.fetchAvailableTiers(event.baseProduct.id, event.baseProduct.eventId),
        _repository.fetchAvailableAddons(initialTickets.first.baseProductId, event.baseProduct.eventId),
      ]);

      final fetchedEvent = results[0] as EventModel?;
      final tiers = results[1] as List<ProductModel>;
      final addons = results[2] as List<ProductModel>;

      if (fetchedEvent == null) {
        emit(state.copyWith(
            status: TicketConfigStatus.error,
            errorMessage: 'Could not load event details. Please try again.'));
        return;
      }

      emit(state.copyWith(
        event: fetchedEvent,
        configuredTickets: initialTickets,
        availableTiers: tiers,
        availableAddons: addons,
        status: TicketConfigStatus.configuring,
      ));

      // Automatically select the first tier as the default for the first ticket
      if (tiers.isNotEmpty) {
        add(TicketTierSelected(selectedTierProduct: tiers.first));
      }
    } catch (e) {
      emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _onInitializeTicketConfigurationForEdit(
    InitializeTicketConfigurationForEdit event,
    Emitter<TicketConfigState> emit,
  ) async {
    // Emit initial status, perhaps 'configuring' or 'initial' then 'configuring'
    emit(state.copyWith(status: TicketConfigStatus.initial, clearErrorMessage: true)); 

    final itemToEdit = event.itemToEdit;
    if (itemToEdit.parentEventProductId == null || itemToEdit.eventId == null) {
      emit(state.copyWith(
        status: TicketConfigStatus.error,
        errorMessage: 'Cannot edit item: Essential product/event identifiers are missing.',
      ));
      return;
    }

    try {
      // Fetch event, base product, selected tier, and other data in parallel
      final results = await Future.wait([
        _repository.fetchEventById(itemToEdit.eventId!),
        _repository.fetchProductById(itemToEdit.parentEventProductId!),
        _repository.fetchProductById(itemToEdit.baseProductId),
        _repository.fetchAvailableTiers(itemToEdit.parentEventProductId!, itemToEdit.eventId),
        _repository.fetchAvailableAddons(itemToEdit.baseProductId, itemToEdit.eventId),
      ]);

      final fetchedEvent = results[0] as EventModel?;
      final baseEventProduct = results[1] as ProductModel?;
      final selectedTier = results[2] as ProductModel?;
      final availableTiers = results[3] as List<ProductModel>;
      final availableAddons = results[4] as List<ProductModel>;

      if (fetchedEvent == null) {
        emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: 'Failed to load event details for editing.'));
        return;
      }
      if (baseEventProduct == null) {
        emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: 'Failed to load base event product details for editing.'));
        return;
      }
      if (selectedTier == null) {
        emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: 'Failed to load selected tier details (ID: ${itemToEdit.baseProductId}) for editing.'));
        return;
      }

      if (availableTiers.isNotEmpty) {
        final previouslySelectedTierId = state.selectedTier?.id;
        ProductModel? tierToSelect;

        if (previouslySelectedTierId != null) {
          // If a tier was already selected (editing), try to find it again
          tierToSelect = availableTiers.firstWhereOrNull(
            (t) => t.id == previouslySelectedTierId,
          );
        }

        // If no tier is selected (or the old one is no longer valid), select the first one as default
        tierToSelect ??= availableTiers.first;

        // Dispatch an event to formally select this tier and update the state
        add(TicketTierSelected(selectedTierProduct: tierToSelect));
      }

      emit(state.copyWith(
        status: TicketConfigStatus.configuring, // Now set to configuring after successful fetches
        configuredTickets: [itemToEdit], // Use itemToEdit directly
        baseEventProduct: baseEventProduct, // The fetched main event product
        currentTicketIndex: 0, // Start with the first (and only) ticket
        availableTiers: availableTiers,
        selectedTier: selectedTier, // Pass the fetched ProductModel for the tier
        availableAddons: availableAddons,
        isEditing: true,
        editingCartItemId: itemToEdit.id,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: TicketConfigStatus.error,
        errorMessage: 'Failed to initialize for editing: ${e.toString()}',
      ));
    }
  }

  /// Handles navigation to the next ticket. If the new ticket does not have a tier selected, auto-select the first available tier.
  Future<void> _onNextAttendeeRequested(
    NextAttendeeRequested event,
    Emitter<TicketConfigState> emit,
  ) async {
    if (state.currentTicketIndex < state.totalTicketsToConfigure - 1) {
      final newIndex = state.currentTicketIndex + 1;
      final currentTicketItem = state.configuredTickets[newIndex];
      try {
        final addons = await _repository.fetchAvailableAddons(currentTicketItem.baseProductId, state.baseEventProduct!.eventId);
        emit(state.copyWith(
          currentTicketIndex: newIndex,
          availableAddons: addons,
          status: TicketConfigStatus.configuring, // Ensure status remains configuring
        ));
      } catch (e) {
        emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: e.toString()));
      }
    }
  }

  Future<void> _onPreviousAttendeeRequested(
    PreviousAttendeeRequested event,
    Emitter<TicketConfigState> emit,
  ) async {
    if (state.currentTicketIndex > 0) {
      final newIndex = state.currentTicketIndex - 1;
      final currentTicketItem = state.configuredTickets[newIndex];
      try {
        final addons = await _repository.fetchAvailableAddons(currentTicketItem.baseProductId, state.baseEventProduct!.eventId);
        emit(state.copyWith(
          currentTicketIndex: newIndex,
          availableAddons: addons,
          status: TicketConfigStatus.configuring, // Ensure status remains configuring
        ));
      } catch (e) {
        emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: e.toString()));
      }
    }
  }

  bool isTicketValid(ClientCartItem ticket) {
    // A ticket is valid if it has a tier selected (baseProductId) and an attendee name.
    return ticket.baseProductId != null &&
        ticket.attendeeName != null &&
        ticket.attendeeName!.trim().isNotEmpty;
  }

  void _onAttendeeNameChanged(
    AttendeeNameChanged event,
    Emitter<TicketConfigState> emit,
  ) {
    if (state.configuredTickets.isEmpty || state.currentTicketIndex >= state.configuredTickets.length) return;

    List<ClientCartItem> updatedTickets = List.from(state.configuredTickets);
    ClientCartItem currentTicket = updatedTickets[state.currentTicketIndex];
    
    updatedTickets[state.currentTicketIndex] = currentTicket.copyWith(attendeeName: event.name);
    
    emit(state.copyWith(
      configuredTickets: updatedTickets,
      isCurrentTicketConfigurationValid: isTicketValid(updatedTickets[state.currentTicketIndex]),
    ));
  }

  Future<void> _onTicketTierSelected(
    TicketTierSelected event,
    Emitter<TicketConfigState> emit,
  ) async {
    if (state.configuredTickets.isEmpty || state.currentTicketIndex >= state.configuredTickets.length) return;

    List<ClientCartItem> updatedTickets = List.from(state.configuredTickets);
    ClientCartItem currentTicket = updatedTickets[state.currentTicketIndex];
    
    updatedTickets[state.currentTicketIndex] = currentTicket.copyWith(
      baseProductId: event.selectedTierProduct.id,
      baseProductName: event.selectedTierProduct.name,
      baseProductPriceCents: event.selectedTierProduct.unitPriceCents,
      unitPriceAtAddCents: event.selectedTierProduct.unitPriceCents, // Update price snapshot
      selectedAddons: [], // Clear addons as they might be tier-specific or dependent on the new tier
      // Preserve parentEventProductId and eventId from the original main event product
      parentEventProductId: state.baseEventProduct?.id, // Use state.baseEventProduct for reliability
      eventId: state.baseEventProduct?.eventId, // Use state.baseEventProduct for reliability
    );

    try {
      final addons = await _repository.fetchAvailableAddons(event.selectedTierProduct.id, state.baseEventProduct?.eventId);
      emit(state.copyWith(
        configuredTickets: updatedTickets,
        availableAddons: addons,
        isCurrentTicketConfigurationValid: isTicketValid(updatedTickets[state.currentTicketIndex]),
      ));
    } catch (e) {
      emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: e.toString()));
    }
  }

  void _onAddonAddedToCurrentTicket(
    AddonAddedToCurrentTicket event,
    Emitter<TicketConfigState> emit,
  ) {
    if (state.configuredTickets.isEmpty || state.currentTicketIndex >= state.configuredTickets.length) return;

    List<ClientCartItem> updatedTickets = List.from(state.configuredTickets);
    ClientCartItem currentTicket = updatedTickets[state.currentTicketIndex];
    
    List<ClientSelectedAddon> updatedAddons = List.from(currentTicket.selectedAddons);
    // Avoid duplicates, update if exists (though addon quantity change is separate event)
    updatedAddons.removeWhere((a) => a.productId == event.addon.productId);
    updatedAddons.add(event.addon);
    
    updatedTickets[state.currentTicketIndex] = currentTicket.copyWith(selectedAddons: updatedAddons);
    emit(state.copyWith(configuredTickets: updatedTickets));
  }

  void _onAddonRemovedFromCurrentTicket(
    AddonRemovedFromCurrentTicket event,
    Emitter<TicketConfigState> emit,
  ) {
     if (state.configuredTickets.isEmpty || state.currentTicketIndex >= state.configuredTickets.length) return;

    List<ClientCartItem> updatedTickets = List.from(state.configuredTickets);
    ClientCartItem currentTicket = updatedTickets[state.currentTicketIndex];
    
    List<ClientSelectedAddon> updatedAddons = List.from(currentTicket.selectedAddons);
    updatedAddons.removeWhere((a) => a.productId == event.addonProductId);
    
    updatedTickets[state.currentTicketIndex] = currentTicket.copyWith(selectedAddons: updatedAddons);
    emit(state.copyWith(configuredTickets: updatedTickets));
  }

  void _onAddonQuantityChangedForCurrentTicket(
    AddonQuantityChangedForCurrentTicket event,
    Emitter<TicketConfigState> emit,
  ) {
    if (state.configuredTickets.isEmpty || state.currentTicketIndex >= state.configuredTickets.length) return;

    List<ClientCartItem> updatedTickets = List.from(state.configuredTickets);
    ClientCartItem currentTicket = updatedTickets[state.currentTicketIndex];
    
    List<ClientSelectedAddon> updatedAddons = List.from(currentTicket.selectedAddons);
    int addonIndex = updatedAddons.indexWhere((a) => a.productId == event.addonProductId);

    if (addonIndex != -1) {
      if (event.newQuantity > 0) {
        updatedAddons[addonIndex] = updatedAddons[addonIndex].copyWith(quantity: event.newQuantity);
      } else {
        // If quantity is 0 or less, remove the addon
        updatedAddons.removeAt(addonIndex);
      }
      updatedTickets[state.currentTicketIndex] = currentTicket.copyWith(selectedAddons: updatedAddons);
      emit(state.copyWith(configuredTickets: updatedTickets));
    }
  }
  
  void _onFinalizeCurrentTicketConfiguration(
    FinalizeCurrentTicketConfiguration event,
    Emitter<TicketConfigState> emit,
  ) {
    print('[TicketConfigBloc] FinalizeCurrentTicketConfiguration called for index: ${state.currentTicketIndex}');
    // This event is typically called when the user confirms the configuration of the *last* ticket in the stepper.
    if (state.currentTicketIndex == state.totalTicketsToConfigure - 1) {
      // All individual ticket configurations are considered done.
      // Transition to a state where the user can submit all tickets to the cart.
      print('[TicketConfigBloc] All tickets have been configured. Emitting allTicketsConfigured status.');
      emit(state.copyWith(status: TicketConfigStatus.allTicketsConfigured));
    } else {
      // This case should ideally not be hit if UI logic is correct (FinalizeCurrentTicketConfiguration should only be called for the last ticket).
      // If it is, it implies a logic error or a different UI flow not accounted for.
      print('[TicketConfigBloc] WARNING: FinalizeCurrentTicketConfiguration called for non-last ticket. Index: ${state.currentTicketIndex}, Total: ${state.totalTicketsToConfigure}');
      // Optionally, force to allTicketsConfigured if this implies all previous ones are done, though this is risky.
      // Or, treat as an error or no-op depending on desired strictness.
    }
  }

  /// Handles submission of all configured tickets to the cart. Emits success status after any async repo call or immediately.
  Future<void> _onSubmitAllConfiguredTicketsToCart(
    SubmitAllConfiguredTicketsToCart event,
    Emitter<TicketConfigState> emit,
  ) async { // Made async for future potential repository calls
    print('[TicketConfigBloc] SubmitAllConfiguredTicketsToCart called.');
    if (state.status != TicketConfigStatus.allTicketsConfigured) {
      print('[TicketConfigBloc] ERROR: SubmitAllConfiguredTicketsToCart called when not all tickets were configured. Status: ${state.status}');
      // Optionally emit an error state or simply return if this is an invalid transition
      emit(state.copyWith(status: TicketConfigStatus.submitting));

    // TODO: Implement repository call to validate or persist tickets if needed
    // For now, immediately emit success so UI can trigger cart add event
    //   print('[TicketConfigBloc] Status changed to success.');
    // } catch (e) {
    //   print('[TicketConfigBloc] Error submitting tickets: $e');
    //   emit(state.copyWith(status: TicketConfigStatus.error, errorMessage: e.toString()));
    // }

    // For now, with MockTicketConfigRepository and UI handling CartBloc addition:
    // We simulate a brief delay for the 'submitting' state to be noticeable if desired.
    await Future.delayed(const Duration(milliseconds: 100)); // Optional delay

    print('[TicketConfigBloc] All configured tickets ready: ${state.configuredTickets.length} items.');
    // The UI (ConfigureTicketMainScreen's BlocConsumer) is responsible for adding these to CartBloc upon success state.
    emit(state.copyWith(status: TicketConfigStatus.success));
    print('[TicketConfigBloc] Status changed to success. UI should now add to CartBloc.');
  }
  }

  Future<void> _onSubmitTicketConfigurationForUpdate(
    SubmitTicketConfigurationForUpdate event,
    Emitter<TicketConfigState> emit,
  ) async {
    if (!state.isEditing || state.configuredTickets.isEmpty) {
      emit(state.copyWith(
        status: TicketConfigStatus.error,
        errorMessage: 'Cannot submit for update: Not in editing mode or no ticket data available.',
      ));
      return;
    }

    // The configuredTickets list should already contain the single, updated item.
    // The primary action here is to signal success for the editing flow.
    // The ConfigureTicketMainScreen listener will then pick this up and
    // dispatch UpdateItemInCartRequested to CartBloc.
    emit(state.copyWith(
      status: TicketConfigStatus.success, 
      // isEditing and configuredTickets are already set correctly from previous steps.
    ));
  }
}
