import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/event_detail_models.dart';
/// Potentially import ProductType enum if you have it, e.g.:
/// import 'package:eventshop_cursor/shared/models/enums/product_type_enum.dart';

/// A tab to display available activities or add-ons for a trip event.
/// This can also include merchandise or other purchasable items related to the event.
class ActivitiesTab extends StatelessWidget {
  /// The full event detail model.
  final FullEventDetailModel eventDetail;

  /// Creates an [ActivitiesTab].
  const ActivitiesTab({Key? key, required this.eventDetail}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Example: Filter products that are activities, rentals, or merchandise
    // final relevantProducts = eventDetail.products
    //     ?.where((p) => p.productType == ProductType.activity || 
    //                    p.productType == ProductType.rental ||
    //                    p.productType == ProductType.merchandise) // Assuming ProductModel has productType
    //     .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Activities & Extras', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16.0),
          // Placeholder content - replace with actual product listing
          const Text('Information about available activities, rentals, merchandise, and other add-ons will be displayed here.'),
          const SizedBox(height: 12.0),
          Text(
            'This section will list items from `eventDetail.products`. You can filter them based on their type (e.g., ACTIVITY, RENTAL, MERCHANDISE, FOOD_VOUCHER) once that data is available and structured in your `ProductModel`.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12.0),
          // Example of how you might list products:
          // if (relevantProducts == null || relevantProducts.isEmpty) ...[
          //   const Text('No specific activities or extras listed for this event yet.'),
          // ] else ...[
          //   ListView.builder(
          //     shrinkWrap: true,
          //     physics: const NeverScrollableScrollPhysics(),
          //     itemCount: relevantProducts.length,
          //     itemBuilder: (context, index) {
          //       final product = relevantProducts[index];
          //       return Card(
          //         margin: const EdgeInsets.symmetric(vertical: 8.0),
          //         child: ListTile(
          //           leading: product.imageUrl != null ? Image.network(product.imageUrl!, width: 50, height: 50, fit: BoxFit.cover) : const Icon(Icons.local_activity),
          //           title: Text(product.name ?? 'Unnamed Item'),
          //           subtitle: Text(product.description ?? 'No description available.'),
          //           trailing: Text(product.priceCents != null ? '\$${(product.priceCents! / 100).toStringAsFixed(2)}' : 'Price TBD'),
          //           onTap: () {
          //             // Handle tap, e.g., show product details or add to cart
          //           },
          //         ),
          //       );
          //     },
          //   ),
          // ],
        ],
      ),
    );
  }
}
