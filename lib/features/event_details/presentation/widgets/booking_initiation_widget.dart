import 'package:eventshop_cursor/features/booking/data/repositories/ticket_config_repository.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/configure_ticket_main_screen.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BookingInitiationWidget extends StatefulWidget {
  final EventModel event;

  const BookingInitiationWidget({super.key, required this.event});

  @override
  State<BookingInitiationWidget> createState() => _BookingInitiationWidgetState();
}

class _BookingInitiationWidgetState extends State<BookingInitiationWidget> {
  int _quantity = 1;
  final int _minQuantity = 1;
  final int _maxQuantity = 10; // Consider making this dynamic based on event.maxPerOrder

  void _incrementQuantity() {
    if (_quantity < _maxQuantity) {
      setState(() {
        _quantity++;
      });
    }
  }

  void _decrementQuantity() {
    if (_quantity > _minQuantity) {
      setState(() {
        _quantity--;
      });
    }
  }

  void _navigateToTicketConfiguration(BuildContext context) {
    final ProductModel baseProduct = ProductModel(
      id: widget.event.id,
      eventId: widget.event.id,
      organizationId: widget.event.organizationId,
      name: widget.event.title,
      descriptionHtml: widget.event.descriptionHtml,
      type: ProductTypeEnum.ticketBase,
      parentProductId: null,
      unitPriceCents: widget.event.isFree ? 0 : (widget.event.lowestTicketPriceCents ?? 0),
      currency: "USD", // Placeholder: Use a dynamic value
      totalQuantityAvailable: widget.event.capacity,
      remainingQuantity: widget.event.capacity,
      maxPerOrder: widget.event.capacity ?? _maxQuantity, // Use event capacity or default
      minPerOrder: _minQuantity,
      saleStartDatetime: widget.event.publishedAt,
      saleEndDatetime: widget.event.endDatetime,
      isTaxable: false,
      taxCodeId: null,
      requiresEventTicket: false,
      requiresSeparateVerificationQr: false,
      isStandalone: true,
      isActive: widget.event.status == 'published',
      displayOrder: 0,
      imageUrl: widget.event.mainImageUrl,
      metadata: null,
      createdAt: widget.event.createdAt,
      updatedAt: widget.event.updatedAt,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => TicketConfigBloc(
            repository: context.read<TicketConfigRepository>(),
          ),
          child: ConfigureTicketMainScreen(
            baseProduct: baseProduct,
            numberOfTickets: _quantity,
          ),
        ),
      ),
    );
  }

 @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    // Define chip-like button style
    final ButtonStyle chipButtonStyle = FilledButton.styleFrom(
      padding: EdgeInsets.symmetric(horizontal: spacing.m, vertical: spacing.s), // Narrower padding
      textStyle: textTheme.labelLarge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // More rounded for chip feel
      ),
      minimumSize: const Size(0, 36), // Adjust height to be more chip-like
    );

    return Padding(
      padding: EdgeInsets.only(bottom: spacing.m), // Standard FAB padding from bottom
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center, // Center the children
        children: <Widget>[
          // Quantity Selector Chip
          Container(
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.99), // Subtle, almost-white background
              borderRadius: BorderRadius.circular(20),
            ),
            padding: EdgeInsets.symmetric(horizontal: spacing.m, vertical: spacing.s), // Match Book Now button
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: _decrementQuantity,
                  iconSize: 18, // Smaller icon
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(), // Remove extra padding
                  visualDensity: VisualDensity.compact,
                  color: colorScheme.onSurface, // Subtle icon color
                  tooltip: 'Decrease quantity',
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.s), // Space around the number
                  child: Text(
                    '$_quantity',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface, // Subtle text color
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _incrementQuantity,
                  iconSize: 18, // Smaller icon
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(), // Remove extra padding
                  visualDensity: VisualDensity.compact,
                  color: colorScheme.onSurface, // Subtle icon color
                  tooltip: 'Increase quantity',
                ),
              ],
            ),
          ),
          SizedBox(width: spacing.m), // Spacing between quantity selector and Book Now button
          // Book Now Button (Chip-like)
          FilledButton(
            onPressed: () => _navigateToTicketConfiguration(context),
            style: chipButtonStyle,
            child: const Text('Book Now'),
          ),
        ],
      ),
    );
  }
}
