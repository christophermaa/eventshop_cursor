import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';
import 'package:eventshop_cursor/features/event_details/presentation/widgets/product_list_item.dart';

/// A section widget that displays a list of products (tickets, add-ons)
/// available for an event.
class EventProductsSection extends StatelessWidget {
  /// The list of products to display.
  final List<ProductModel> products;

  /// Creates an EventProductsSection.
  const EventProductsSection({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (products.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            'No tickets or add-ons currently available for this event.',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Text(
            'Tickets & Add-ons',
            style: theme.textTheme.headlineSmall,
          ),
        ),
        ListView.builder(
          shrinkWrap: true, // Important for nesting in Column/ScrollView
          physics: const NeverScrollableScrollPhysics(), // To prevent nested scrolling issues
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductListItem(product: product);
          },
        ),
      ],
    );
  }
}
