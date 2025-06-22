// lib/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_state.dart
part of 'ticket_config_bloc.dart';

enum TicketConfigStatus {
  initial,
  configuring,
  allTicketsConfigured, // All individual tickets have been finalized
  submitting, // In the process of adding to the main cart
  success, // Successfully submitted to CartBloc
  error
}

class TicketConfigState extends Equatable {
  final TicketConfigStatus status;
  final EventModel? event;
  final ProductModel? baseEventProduct;
  final int totalTicketsToConfigure;
  final int currentTicketIndex;
  final List<ClientCartItem> configuredTickets;
  final bool isCurrentTicketConfigurationValid;
  final ProductModel? selectedTier; // Field for the currently selected tier
  final List<ProductModel>? availableTiers;
  final List<ProductModel>? availableAddons;
  final String? errorMessage;
  final bool isEditing; // Added for edit flow
  final String? editingCartItemId; // Added for edit flow

  const TicketConfigState({
    this.status = TicketConfigStatus.initial,
    this.event,
    this.baseEventProduct,
    this.totalTicketsToConfigure = 1,
    this.currentTicketIndex = 0,
    this.configuredTickets = const [],
    this.isCurrentTicketConfigurationValid = false,
    this.selectedTier, // Added to constructor
    this.availableTiers,
    this.availableAddons,
    this.errorMessage,
    this.isEditing = false, // Default to not editing
    this.editingCartItemId, // Null when not editing
  });

  factory TicketConfigState.initial() {
    return const TicketConfigState();
  }

  ClientCartItem get currentTicketBeingConfigured {
    if (configuredTickets.isNotEmpty && currentTicketIndex >= 0 && currentTicketIndex < configuredTickets.length) {
      return configuredTickets[currentTicketIndex];
    }
    throw StateError('Attempted to access currentTicketBeingConfigured when not available or index out of bounds. Index: $currentTicketIndex, Count: ${configuredTickets.length}');
  }

  TicketConfigState copyWith({
    TicketConfigStatus? status,
    EventModel? event,
    ProductModel? baseEventProduct,
    int? totalTicketsToConfigure,
    int? currentTicketIndex,
    List<ClientCartItem>? configuredTickets,
    bool? isCurrentTicketConfigurationValid,
    ProductModel? selectedTier, // Added selectedTier parameter
    List<ProductModel>? availableTiers,
    List<ProductModel>? availableAddons,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? isEditing, // To update isEditing status
    String? editingCartItemId, // To set the ID of item being edited
    bool clearEditingCartItemId = false, // To clear editingCartItemId (e.g., after edit completion)
    bool setNullBaseEventProduct = false,
    bool setNullAvailableTiers = false,
    bool setNullAvailableAddons = false,
  }) {
    return TicketConfigState(
      status: status ?? this.status,
      event: event ?? this.event,
      baseEventProduct: setNullBaseEventProduct ? null : baseEventProduct ?? this.baseEventProduct,
      totalTicketsToConfigure: totalTicketsToConfigure ?? this.totalTicketsToConfigure,
      currentTicketIndex: currentTicketIndex ?? this.currentTicketIndex,
      configuredTickets: configuredTickets ?? this.configuredTickets,
      isCurrentTicketConfigurationValid: isCurrentTicketConfigurationValid ?? this.isCurrentTicketConfigurationValid,
      selectedTier: selectedTier ?? this.selectedTier, // Use the new parameter
      availableTiers: setNullAvailableTiers ? null : availableTiers ?? this.availableTiers,
      availableAddons: setNullAvailableAddons ? null : availableAddons ?? this.availableAddons,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
      isEditing: isEditing ?? this.isEditing,
      editingCartItemId: clearEditingCartItemId ? null : (editingCartItemId ?? this.editingCartItemId),
    );
  }

  bool get allTicketsConfigured {
    if (configuredTickets.isEmpty) return false;
    return configuredTickets.every((ticket) =>
      (ticket.baseProductId != null && ticket.baseProductId.isNotEmpty) &&
      ((ticket.attendeeName ?? '').trim().isNotEmpty)
    );
  }

  @override
  List<Object?> get props => [
        status,
        event,
        baseEventProduct,
        totalTicketsToConfigure,
        currentTicketIndex,
        configuredTickets,
        isCurrentTicketConfigurationValid,
        selectedTier, // Added to props
        availableTiers,
        availableAddons,
        errorMessage,
        isEditing, // Added to props
        editingCartItemId, // Added to props
      ];
}
