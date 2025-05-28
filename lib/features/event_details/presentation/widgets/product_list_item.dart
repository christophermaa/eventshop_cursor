import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';
import 'package:intl/intl.dart'; // For currency formatting

/// A widget that displays a single product item from the event details.
class ProductListItem extends StatelessWidget {
  /// The product data model to display.
  final ProductModel product;

  /// Creates a ProductListItem.
  const ProductListItem({super.key, required this.product});

  String _formatPrice(int? priceCents, String? currencyCode) {
    if (priceCents == null || currencyCode == null) {
      return 'N/A';
    }
    final currencyFormat = NumberFormat.currency(
      locale: 'en_US', // Adjust locale as needed or make it dynamic
      symbol: currencyCode, // This might not always work for all currency codes, might need a map
      decimalDigits: 2,
    );
    // NumberFormat.currency expects the amount in major units
    return currencyFormat.format(priceCents / 100);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              product.name ?? 'Unnamed Product',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8.0),
            // TODO: Implement proper HTML rendering or stripping for description
            // For now, just display as is, which might show raw HTML tags.
            if (product.descriptionHtml != null && product.descriptionHtml!.isNotEmpty)
              Text(
                product.descriptionHtml!,
                style: theme.textTheme.bodyMedium,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            if (product.descriptionHtml != null && product.descriptionHtml!.isNotEmpty)
              const SizedBox(height: 8.0),
            Text(
              _formatPrice(product.unitPriceCents, product.currency),
              style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary),
            ),
            // TODO: Add quantity selector or 'Add to Cart' button later
          ],
        ),
      ),
    );
  }
}
