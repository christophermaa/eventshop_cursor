import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_selected_addon_model.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';

class AddonSelectionStepViewWidget extends StatelessWidget {
  final ClientCartItem currentTicket;
  final List<ProductModel> availableAddons;

  const AddonSelectionStepViewWidget({
    super.key,
    required this.currentTicket,
    required this.availableAddons,
  });

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    final NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'en_US', // Adjust locale as needed
      symbol: '\$', // Adjust currency symbol as needed
    );

    if (availableAddons.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.m),
        child: Text(
          'No add-ons available for this ticket.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Add-ons',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: spacing.s),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: availableAddons.length,
            itemBuilder: (context, index) {
              final addonProduct = availableAddons[index];
              final selectedAddon = currentTicket.selectedAddons.firstWhere(
                (sa) => sa.productId == addonProduct.id,
                orElse: () => ClientSelectedAddon.empty(), // Use a sentinel for not found
              );
              final bool isSelected = selectedAddon.productId.isNotEmpty;

              return Card(
                margin: EdgeInsets.only(bottom: spacing.s),
                elevation: 0.5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(spacing.borderRadiusMedium),
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5),
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    CheckboxListTile(
                      title: Text(addonProduct.name, style: Theme.of(context).textTheme.titleSmall),
                      subtitle: Text(
                        '${addonProduct.descriptionHtml ?? ''}\nPrice: ${currencyFormatter.format(addonProduct.unitPriceCents / 100)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      value: isSelected,
                      onChanged: (bool? value) {
                        if (value == true) {
                          // Add addon with quantity 1
                          final newSelectedAddon = ClientSelectedAddon(
                            productId: addonProduct.id,
                            productName: addonProduct.name,
                            productPriceCents: addonProduct.unitPriceCents,
                            quantity: 1, // Default quantity when first selected
                          );
                          context.read<TicketConfigBloc>().add(AddonAddedToCurrentTicket(addon: newSelectedAddon));
                        } else {
                          // Remove addon
                          context.read<TicketConfigBloc>().add(AddonRemovedFromCurrentTicket(addonProductId: addonProduct.id));
                        }
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.only(left: spacing.s, right: spacing.m, top: spacing.xs, bottom: spacing.xs),
                    ),
                    if (isSelected)
                      Padding(
                        padding: EdgeInsets.only(left: spacing.xxl, right: spacing.m, bottom: spacing.s),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Quantity:', style: Theme.of(context).textTheme.bodyMedium),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove_circle_outline),
                                  iconSize: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                  onPressed: selectedAddon.quantity > 1
                                      ? () {
                                          context.read<TicketConfigBloc>().add(
                                                AddonQuantityChangedForCurrentTicket(
                                                  addonProductId: addonProduct.id,
                                                  newQuantity: selectedAddon.quantity - 1,
                                                ),
                                              );
                                        }
                                      : null, // Disable if quantity is 1
                                ),
                                Text('${selectedAddon.quantity}', style: Theme.of(context).textTheme.bodyLarge),
                                IconButton(
                                  icon: const Icon(Icons.add_circle_outline),
                                  iconSize: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                  onPressed: () {
                                    // You might want to add a max quantity check here based on product availability
                                    context.read<TicketConfigBloc>().add(
                                          AddonQuantityChangedForCurrentTicket(
                                            addonProductId: addonProduct.id,
                                            newQuantity: selectedAddon.quantity + 1,
                                          ),
                                        );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}