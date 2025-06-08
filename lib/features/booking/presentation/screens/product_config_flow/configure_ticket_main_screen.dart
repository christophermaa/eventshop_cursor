import 'package:eventshop_cursor/features/booking/data/repositories/ticket_config_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart'; // For cartItemToEdit
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
// TODO: Adjust CartBloc import path if necessary
import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/attendee_name_step_view_widget.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/tier_selection_step_view_widget.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/addon_selection_step_view_widget.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/configured_item_summary_widget.dart';
// ClientCartItem model is now implicitly available via TicketConfigState
import 'package:go_router/go_router.dart'; // Added for context.go()
import 'package:eventshop_cursor/core/navigation/route_names.dart';

class ConfigureTicketMainScreen extends StatefulWidget {

  final ProductModel? baseProduct; // Now accessed via widget.baseProduct
  final int? numberOfTickets; // Now accessed via widget.numberOfTickets
  final ClientCartItem? cartItemToEdit; // Added for editing mode, now accessed via widget.cartItemToEdit

  const ConfigureTicketMainScreen({
    super.key,
    this.baseProduct,
    this.numberOfTickets,
    this.cartItemToEdit,
  }) : assert(
         (baseProduct != null && numberOfTickets != null && cartItemToEdit == null) || 
         (cartItemToEdit != null && baseProduct == null && numberOfTickets == null),
         'Either (baseProduct & numberOfTickets) or cartItemToEdit must be provided, but not both groups.'
       );

  @override
  State<ConfigureTicketMainScreen> createState() => _ConfigureTicketMainScreenState();
}

class _ConfigureTicketMainScreenState extends State<ConfigureTicketMainScreen> {

  Widget _buildProgressTextWidget(TicketConfigState state, BuildContext context, int totalTickets) {
    if (state.isEditing) {
      return Text(
        'Review and Update Your Ticket',
        style: Theme.of(context).textTheme.titleMedium,
        textAlign: TextAlign.center,
      );
    } else if (totalTickets > 0) {
      return Text(
        'Configuring Ticket ${state.currentTicketIndex + 1} of $totalTickets',
        style: Theme.of(context).textTheme.titleMedium,
        textAlign: TextAlign.center,
      );
    }
    return const SizedBox.shrink(); // Return an empty widget if no text is needed
  }

  late final TicketConfigBloc _ticketConfigBloc;

  @override
  void initState() {
    super.initState();
    final ticketConfigRepository = context.read<TicketConfigRepository>();
    _ticketConfigBloc = TicketConfigBloc(repository: ticketConfigRepository);

    if (widget.cartItemToEdit != null) {
      _ticketConfigBloc.add(InitializeTicketConfigurationForEdit(itemToEdit: widget.cartItemToEdit!));
    } else {
      _ticketConfigBloc.add(InitializeTicketConfiguration(
        baseProduct: widget.baseProduct!, // Not null due to assert
        numberOfTickets: widget.numberOfTickets!, // Not null due to assert
      ));
    }
  }

  @override
  void dispose() {
    _ticketConfigBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;

    // Using MockTicketConfigRepository directly for now. Proper DI should be used later.
    return BlocProvider.value(
      value: _ticketConfigBloc,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.cartItemToEdit != null ? 'Edit Your Ticket' : 'Configure Your Tickets'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        body: BlocConsumer<TicketConfigBloc, TicketConfigState>(
          listener: (context, state) {
            if (state.status == TicketConfigStatus.success) {
              if (state.isEditing) { // Handle edit success
                if (state.configuredTickets.isNotEmpty) {
                  final cartBloc = context.read<CartBloc>();
                  // Assuming UpdateItemInCartRequested takes a single ClientCartItem
                  // This event will be created in CartBloc later.
                  cartBloc.add(UpdateItemInCartRequested(itemToUpdate: state.configuredTickets.first)); 
                  
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Ticket Updated'),
                      content: const Text('Your ticket has been successfully updated.'),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Continue Shopping'),
                          onPressed: () {
                            Navigator.of(dialogContext).pop(); // Close dialog
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop(); 
                            }
                          },
                        ),
                        ElevatedButton(
                          child: const Text('View Cart'),
                          onPressed: () {
                            Navigator.of(dialogContext).pop(); // Close dialog
                            context.go(RouteNames.bookingCart);
                          },
                        ),
                      ],
                    ),
                  );
                } else {
                  // This case should ideally not occur if TicketConfigBloc logic for editing is sound
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Update complete, but no ticket data to process.')),
                  );
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                }
              } else { // Handle new ticket add success (original logic)
                if (state.configuredTickets.isNotEmpty) {
                  final cartBloc = context.read<CartBloc>();
                  final configuredTickets = state.configuredTickets;
                  cartBloc.add(AddMultipleItemsToCartRequested(itemsToAdd: configuredTickets));

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Tickets Added to Cart'),
                      content: Text('${configuredTickets.length} ticket(s) have been successfully added to your cart.'),
                      actions: <Widget>[
                        TextButton(
                          child: const Text('Continue Shopping'),
                          onPressed: () {
                            Navigator.of(dialogContext).pop(); // Close dialog
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          },
                        ),
                        ElevatedButton(
                          child: const Text('View Cart'),
                          onPressed: () {
                            Navigator.of(dialogContext).pop(); // Close dialog
                            context.go(RouteNames.bookingCart);
                          },
                        ),
                      ],
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Configuration complete, but no tickets to add.')),
                  );
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                }
              }
            } else if (state.status == TicketConfigStatus.error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: ${state.errorMessage ?? "Unknown error"}')),
              );
            }
          },
          builder: (context, state) {
            if (state.status == TicketConfigStatus.initial || state.baseEventProduct == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final totalTickets = state.totalTicketsToConfigure;
            final bool canSubmitAllTickets = state.status == TicketConfigStatus.allTicketsConfigured;

            List<Step> steps = List.generate(totalTickets, (index) {
              final ticketNumber = index + 1;
              final bool isActive = index == state.currentTicketIndex;
              String? subtitleText;
              if (isActive && state.configuredTickets.length > index) {
                final activeTicketData = state.configuredTickets[index];
                if (activeTicketData.attendeeName?.isNotEmpty == true) {
                  subtitleText = 'For: ${activeTicketData.attendeeName}';
                }
              }

              StepState currentStepState;
              if (isActive) {
                currentStepState = StepState.editing;
              } else if (index < state.currentTicketIndex) {
                // Assuming previous steps are 'complete' once moved past.
                // A more robust BLoC-driven status per ticket would be better here.
                currentStepState = StepState.complete;
              } else {
                currentStepState = StepState.indexed;
              }

              return Step(
                title: Text('Ticket $ticketNumber of $totalTickets'),
                subtitle: subtitleText != null ? Text(subtitleText) : null,
                content: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (state.configuredTickets.length > index) 
                      AttendeeNameStepViewWidget(currentTicket: state.configuredTickets[index]),
                    SizedBox(height: spacing.m),
                    if (state.configuredTickets.length > index) 
                      TierSelectionStepViewWidget(
                        currentTicket: state.configuredTickets[index],
                        availableTiers: state.availableTiers ?? [],
                      ),
                    SizedBox(height: spacing.m),
                    if (state.configuredTickets.length > index)
                      AddonSelectionStepViewWidget(
                        currentTicket: state.configuredTickets[index],
                        availableAddons: state.availableAddons ?? [],
                      ),
                    SizedBox(height: spacing.m),
                    if (state.configuredTickets.length > index)
                      ConfiguredItemSummaryWidget(
                        configuredItem: state.configuredTickets[index],
                      ),
                  ],
                ),
                isActive: isActive,
                state: currentStepState,
              );
            });

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(spacing.m),
                  child: Column(
                    children: [
                      Text(
                        state.baseEventProduct!.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      if (totalTickets > 0 || state.isEditing) SizedBox(height: spacing.s), // Ensure spacing if any progress text is shown
                      _buildProgressTextWidget(state, context, totalTickets),
                    ],
                  )
                ),
                Expanded(
                  child: Stepper(
                    currentStep: state.currentTicketIndex,
                    onStepTapped: (index) {
                      // Allow navigation only if the target step is not in the future beyond the next configurable one
                      // Or, more simply, let the BLoC decide if navigation is allowed.
                      // For now, direct tap might be complex to manage with BLoC state, focusing on Next/Prev.
                      // context.read<TicketConfigBloc>().add(GoToSpecificTicketRequested(index: index));
                    },
                    onStepContinue: () {
                      final bloc = context.read<TicketConfigBloc>();
                      if (state.currentTicketIndex < totalTickets - 1) {
                        bloc.add(NextAttendeeRequested());
                      } else {
                        bloc.add(const FinalizeCurrentTicketConfiguration());
                      }
                    },
                    onStepCancel: () {
                      if (state.currentTicketIndex > 0) {
                        context.read<TicketConfigBloc>().add(PreviousAttendeeRequested());
                      }
                    },
                    steps: steps,
                    type: StepperType.vertical, // Or StepperType.horizontal
                    controlsBuilder: (BuildContext context, ControlsDetails details) {
                      final bool isLastStep = state.currentTicketIndex == totalTickets - 1;
                      return Padding(
                        padding: EdgeInsets.only(top: spacing.m),
                        child: Row(
                          children: <Widget>[
                            ElevatedButton(
                              onPressed: details.onStepContinue,
                              child: Text(isLastStep ? 'Review & Finalize' : 'Next'),
                            ),
                            if (state.currentTicketIndex > 0)
                              TextButton(
                                onPressed: details.onStepCancel,
                                child: const Text('Previous'),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(spacing.m),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: spacing.m),
                      backgroundColor: canSubmitAllTickets
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.12),
                      foregroundColor: canSubmitAllTickets
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                      minimumSize: const Size(double.infinity, 36),
                    ),
                    onPressed: canSubmitAllTickets
                        ? () {
                            final bloc = context.read<TicketConfigBloc>();
                            if (state.isEditing) {
                              bloc.add(SubmitTicketConfigurationForUpdate()); // New event
                            } else {
                              bloc.add(SubmitAllConfiguredTicketsToCart()); // Existing event
                            }
                          }
                        : null,
                    child: Text(
                      state.isEditing
                          ? 'Update Ticket'
                          : (totalTickets > 0 ? 'Add All $totalTickets Tickets to Cart' : 'Add Ticket to Cart'),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}