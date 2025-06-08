import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For currency formatting

import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
// import 'package:eventshop_cursor/features/booking/data/models/client_selected_addon_model.dart'; // Unused: ClientCartItem handles this
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class CartItemCardWidget extends StatelessWidget {
  final ClientCartItem cartItem;
  final VoidCallback onEditPressed;
  final VoidCallback onRemovePressed;

  const CartItemCardWidget({
    super.key,
    required this.cartItem,
    required this.onEditPressed,
    required this.onRemovePressed,
  });

  // Helper to format currency
  String _formatCurrency(int amountCents) {
    final format = NumberFormat.currency(locale: 'en_US', symbol: '\$', decimalDigits: 2);
    return format.format(amountCents / 100);
  }

  int _calculateSubtotalCents() {
    int subtotal = cartItem.baseProductPriceCents;
    for (final addon in cartItem.selectedAddons) {
      subtotal += addon.productPriceCents * addon.quantity;
    }
    return subtotal;
  }

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final subtotalCents = _calculateSubtotalCents();

    return Card(
      margin: EdgeInsets.symmetric(vertical: spacing.s, horizontal: spacing.m),
      child: Padding(
        padding: EdgeInsets.all(spacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Base Product Name and Price
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    cartItem.baseProductName,
                    style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  _formatCurrency(cartItem.baseProductPriceCents),
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: spacing.s),

            // Attendee Name (if available)
            if (cartItem.attendeeName != null && cartItem.attendeeName!.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(bottom: spacing.s),
                child: Text('Attendee: ${cartItem.attendeeName}', style: textTheme.bodyMedium),
              ),

            // Selected Add-ons (using ExpansionTile)
            if (cartItem.selectedAddons.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text('Add-ons (${cartItem.selectedAddons.length})', style: textTheme.labelLarge),
                children: cartItem.selectedAddons.map((addon) {
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: spacing.s),
                    title: Text('${addon.productName} (x${addon.quantity})'),
                    trailing: Text(_formatCurrency(addon.productPriceCents * addon.quantity)),
                  );
                }).toList(),
              )
            else
              Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.xs),
                child: Text('No add-ons selected.', style: textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
              ),
            
            Divider(height: spacing.m),

            // Subtotal for this item
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Subtotal:', style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text(
                  _formatCurrency(subtotalCents),
                  style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            SizedBox(height: spacing.m),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                  onPressed: onEditPressed,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: spacing.s, vertical: spacing.xs),
                    textStyle: textTheme.labelMedium,
                  ),
                ),
                SizedBox(width: spacing.s),
                TextButton.icon(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Remove'),
                  onPressed: onRemovePressed,
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                    padding: EdgeInsets.symmetric(horizontal: spacing.s, vertical: spacing.xs),
                    textStyle: textTheme.labelMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
