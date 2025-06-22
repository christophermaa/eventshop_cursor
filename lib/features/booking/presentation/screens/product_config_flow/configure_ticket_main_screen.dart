import 'package:eventshop_cursor/core/navigation/route_names.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/configured_item_summary_widget.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/addon_selection_step_view_widget.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/attendee_name_step_view_widget.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/widgets/tier_selection_step_view_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/app_router.dart' show rootNavigatorKey;
import 'package:intl/intl.dart';

class ConfigureTicketMainScreen extends StatefulWidget {
  final ProductModel? baseProduct;
  final int? numberOfTickets;
  final ClientCartItem? cartItemToEdit;

  const ConfigureTicketMainScreen({
    super.key,
    this.baseProduct,
    this.numberOfTickets,
    this.cartItemToEdit,
  }) : assert(
          (baseProduct != null && numberOfTickets != null) ||
              (cartItemToEdit != null),
          'Either baseProduct and numberOfTickets must be provided, or cartItemToEdit must be provided.',
        );

  @override
  State<ConfigureTicketMainScreen> createState() =>
      _ConfigureTicketMainScreenState();
}

class _ConfigureTicketMainScreenState extends State<ConfigureTicketMainScreen> {
  @override
  void initState() {
    super.initState();
    _initializeConfig();
  }

  @override
  void didUpdateWidget(covariant ConfigureTicketMainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Defensive: if BLoC state has been reset (e.g., after ResetTicketConfig), re-initialize
    _initializeConfig();
  }

  void _initializeConfig() {
    final bloc = context.read<TicketConfigBloc>();
    final state = bloc.state;
    // Only initialize if we're in initial state or have no configured tickets (prevents duplicate init)
    if (state.status == TicketConfigStatus.initial || state.configuredTickets.isEmpty) {
      if (widget.cartItemToEdit != null) {
        bloc.add(
          InitializeTicketConfigurationForEdit(
            itemToEdit: widget.cartItemToEdit!,
          ),
        );
      } else {
        bloc.add(
          InitializeTicketConfiguration(
            baseProduct: widget.baseProduct!,
            numberOfTickets: widget.numberOfTickets!,
          ),
        );
      }
    }
  }

  void _showSuccessDialog(BuildContext context, bool isEditing) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(isEditing ? 'Ticket Updated' : 'Tickets Added to Cart'),
          content: Text(isEditing
              ? 'Your ticket has been successfully updated.'
              : 'The tickets have been added to your cart.'),
          actions: <Widget>[
            TextButton(
              child: const Text('View Cart'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                context.goNamed(RouteNames.bookingCart);
              },
            ),
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (!isEditing) {
                  context.pop();
                }
              },
            ),
          ],
        );
      },
    ).then((_) {
      if (isEditing) {
        context.pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TicketConfigBloc, TicketConfigState>(
      listener: (context, state) {
        if (state.status == TicketConfigStatus.success) {
          if (state.isEditing) {
            context.read<CartBloc>().add(UpdateItemInCartRequested(
                itemToUpdate: state.currentTicketBeingConfigured));
            _showSuccessDialog(context, true);
          } else {
            context.read<CartBloc>().add(AddMultipleItemsToCartRequested(itemsToAdd: state.configuredTickets));
            // Show dialog to proceed to checkout or continue shopping
            showDialog(
              context: context,
              builder: (BuildContext dialogContext) {
                return AlertDialog(
                  title: const Text('Tickets Added to Cart'),
                  content: const Text('Your tickets have been added to the cart.'),
                  actions: <Widget>[
                    TextButton(
                      child: const Text('Proceed to Checkout'),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        context.goNamed(RouteNames.bookingCart);
                      },
                    ),
                    TextButton(
                      child: const Text('Continue Shopping'),
                      onPressed: () {
  // 1. Close the dialog using the root navigator.
  Navigator.of(dialogContext, rootNavigator: true).pop();

  // 2. Reset the ticket config state.
  context.read<TicketConfigBloc>().add(const ResetTicketConfig());

  // 3. Immediately navigate to discovery for a clean, predictable UX.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    context.go(RouteNames.discovery);
  });
},
                    ),
                  ],
                );
              },
            );
          }
        } else if (state.status == TicketConfigStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.errorMessage}')),
          );
        }
      },
      builder: (context, state) {
        final event = state.event;
        if (state.status == TicketConfigStatus.initial || event == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Defensive: If there are no configured tickets, show a friendly message instead of crashing or looping
        if (state.configuredTickets.isEmpty) {
          return Scaffold(
            body: Center(
              child: Text(
                'No tickets to configure. Please try again or start a new booking.',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final totalPriceCents = state.configuredTickets
            .fold(0, (sum, item) => sum + item.totalPriceCents);

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: Theme.of(context).colorScheme.surface,
                title: Text(event.title),
                bottom: _TicketProgressNavigator(
                  currentTicketIndex: state.currentTicketIndex,
                  totalTickets: state.totalTicketsToConfigure,
                  onPrevious: () => context
                      .read<TicketConfigBloc>()
                      .add(const PreviousAttendeeRequested()),
                  onNext: () => context
                      .read<TicketConfigBloc>()
                      .add(const NextAttendeeRequested()),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    _TicketConfigSteps(
                      key: ValueKey(state.currentTicketBeingConfigured.id),
                      currentTicket: state.currentTicketBeingConfigured,
                      availableTiers: state.availableTiers ?? [],
                      availableAddons: state.availableAddons ?? [],
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: _BottomSummaryBar(
            key: const ValueKey('BottomSummaryBar'),
            allTicketsConfigured: state.status == TicketConfigStatus.allTicketsConfigured,
            isEditing: state.isEditing,
            currentTicketPriceCents:
                state.currentTicketBeingConfigured.totalPriceCents,
            totalPriceCents: totalPriceCents,
            currentTicketIndex: state.currentTicketIndex,
            totalTickets: state.totalTicketsToConfigure,
          ),
        );
      },
    );
  }
}

class _TicketProgressNavigator extends StatelessWidget
    implements PreferredSizeWidget {
  final int currentTicketIndex;
  final int totalTickets;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const _TicketProgressNavigator({
    required this.currentTicketIndex,
    required this.totalTickets,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyles = theme.textTheme;

    return Container(
      color: colorScheme.surface,
      height: preferredSize.height,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new),
            onPressed: currentTicketIndex > 0 ? onPrevious : null,
            color: colorScheme.primary,
            tooltip: 'Previous Ticket',
            iconSize: 20,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Ticket ${currentTicketIndex + 1} of $totalTickets',
              style: textStyles.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: currentTicketIndex < totalTickets - 1 ? onNext : null,
            color: colorScheme.primary,
            tooltip: 'Next Ticket',
            iconSize: 20,
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight - 10);
}

class _TicketConfigSteps extends StatelessWidget {
  final ClientCartItem currentTicket;
  final List<ProductModel> availableTiers;
  final List<ProductModel> availableAddons;

  const _TicketConfigSteps({
    super.key,
    required this.currentTicket,
    required this.availableTiers,
    required this.availableAddons,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      _ConfigStepData(
        title: 'Attendee Details',
        content: AttendeeNameStepViewWidget(
          key: ValueKey('name_${currentTicket.id}'),
          currentTicket: currentTicket,
        ),
      ),
      _ConfigStepData(
        title: 'Ticket Tier',
        content: TierSelectionStepViewWidget(
          key: ValueKey('tier_${currentTicket.id}'),
          availableTiers: availableTiers,
          currentTicket: currentTicket,
        ),
      ),
      if (availableAddons.isNotEmpty)
        _ConfigStepData(
          title: 'Customize',
          content: AddonSelectionStepViewWidget(
            key: ValueKey('addons_${currentTicket.id}'),
            availableAddons: availableAddons,
            currentTicket: currentTicket,
          ),
        ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          const SizedBox(height: 24),
          ...List.generate(steps.length, (index) {
            return _ConfigStep(
              stepNumber: index + 1,
              title: steps[index].title,
              content: steps[index].content,
              isLastStep: index == steps.length - 1,
            );
          }),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

class _ConfigStepData {
  final String title;
  final Widget content;

  _ConfigStepData({required this.title, required this.content});
}

class _ConfigStep extends StatelessWidget {
  final int stepNumber;
  final String title;
  final Widget content;
  final bool isLastStep;

  const _ConfigStep({
    required this.stepNumber,
    required this.title,
    required this.content,
    this.isLastStep = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyles = theme.textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: colorScheme.primary,
              child: Text(
                '$stepNumber',
                style: textStyles.labelLarge?.copyWith(color: colorScheme.onPrimary),
              ),
            ),
            if (!isLastStep)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Container(
                  width: 2,
                  height: 48, // Fixed reasonable height for step line
                  color: colorScheme.outline.withOpacity(0.5),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Align title with circle avatar
              Transform.translate(
                offset: const Offset(0, 4), // Adjust for better vertical alignment
                child: Text(
                  title,
                  style: textStyles.titleLarge,
                ),
              ),
              const SizedBox(height: 16),
              content,
              if (!isLastStep) const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }
}

class _BottomSummaryBar extends StatelessWidget {
  final bool allTicketsConfigured;
  final bool isEditing;
  final int currentTicketPriceCents;
  final int totalPriceCents;
  final int currentTicketIndex;
  final int totalTickets;

  const _BottomSummaryBar({
    super.key,
    required this.allTicketsConfigured,
    required this.isEditing,
    required this.currentTicketPriceCents,
    required this.totalPriceCents,
    required this.currentTicketIndex,
    required this.totalTickets,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyles = theme.textTheme;
    final colorScheme = theme.colorScheme;

    final currencyFormat =
        NumberFormat.simpleCurrency(locale: 'en_US', decimalDigits: 2);
    final ticketPriceFormatted =
        currencyFormat.format(currentTicketPriceCents / 100);
    final totalPriceFormatted = currencyFormat.format(totalPriceCents / 100);

    final bool onLastTicket = currentTicketIndex == totalTickets - 1;
    final bool allTicketsAreValid = context.select((TicketConfigBloc bloc) =>
        bloc.state.configuredTickets.every(bloc.isTicketValid));

    final buttonText = isEditing ? 'Update Ticket' : 'Finalize Tickets';
    final VoidCallback? onPressedAction;

    if (isEditing) {
      // For editing, enable the button if the single ticket is valid.
      onPressedAction = allTicketsAreValid
          ? () => context
              .read<TicketConfigBloc>()
              .add(const SubmitTicketConfigurationForUpdate())
          : null;
    } else if (onLastTicket && allTicketsAreValid) {
      // For new tickets, enable only on the last ticket when all are valid.
      onPressedAction = () {
        // Show the summary bottom sheet
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => BlocProvider.value(
            value: BlocProvider.of<TicketConfigBloc>(context),
            child: const _ConfiguredTicketsSummarySheet(),
          ),
        );
      };
    } else {
      onPressedAction = null; // Button is disabled otherwise
    }

    // Bottom bar logic update: Show 'Next Ticket' if not last ticket and current is valid, else 'Finalize Tickets' on last ticket and all valid
final bool showNextTicketButton = !onLastTicket && allTicketsAreValid;
final bool showFinalizeButton = onLastTicket && allTicketsAreValid;

final nextTicketButton = FilledButton.icon(
  onPressed: showNextTicketButton
      ? () => context.read<TicketConfigBloc>().add(const NextAttendeeRequested())
      : null,
  icon: const Icon(Icons.arrow_forward),
  label: const Text('Next Ticket'),
  style: FilledButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    textStyle: textStyles.labelLarge,
  ),
);

final finalizeButton = FilledButton.icon(
  onPressed: showFinalizeButton ? onPressedAction : null,
  icon: const Icon(Icons.shopping_cart_checkout),
  label: Text(buttonText),
  style: FilledButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    textStyle: textStyles.labelLarge,
  ),
);

return BottomAppBar(
  padding: EdgeInsets.zero,
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 16,
            runSpacing: 4,
            alignment: WrapAlignment.start,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              RichText(
                text: TextSpan(
                  text: 'Ticket: ',
                  style: textStyles.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
                  children: [
                    TextSpan(
                      text: ticketPriceFormatted,
                      style: textStyles.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              RichText(
                text: TextSpan(
                  text: 'Total: ',
                  style: textStyles.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                  children: [
                    TextSpan(
                      text: totalPriceFormatted,
                      style: textStyles.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        if (showNextTicketButton) nextTicketButton,
        if (showFinalizeButton) finalizeButton,
      ],
    ),
  ),
);
  }
}

class _ConfiguredTicketsSummarySheet extends StatelessWidget {
  const _ConfiguredTicketsSummarySheet();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TicketConfigBloc>().state;
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.5,
      maxChildSize: 1.0, // Allow full expansion
      minChildSize: 0.3,
      builder: (BuildContext context, ScrollController scrollController) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              // Handle for pulling up/down
              Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Text('Review Your Tickets', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: state.configuredTickets.length,
                  itemBuilder: (context, index) {
                    final item = state.configuredTickets[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ConfiguredItemSummaryWidget(configuredItem: item),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.shopping_cart_checkout),
                  label: const Text('Add to Cart'),
                  onPressed: () {
                    context
                        .read<TicketConfigBloc>()
                        .add(const SubmitAllConfiguredTicketsToCart());
                    Navigator.of(context).pop(); // Close the bottom sheet
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: theme.textTheme.titleMedium,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}