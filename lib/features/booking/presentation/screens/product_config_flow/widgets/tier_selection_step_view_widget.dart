import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart'; // For currency formatting
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';


class TierSelectionStepViewWidget extends StatelessWidget {
  final ClientCartItem currentTicket;
  final List<ProductModel> availableTiers;

  const TierSelectionStepViewWidget({
    super.key,
    required this.currentTicket,
    required this.availableTiers,
  });

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    final NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'en_US', // Adjust locale as needed based on your app's localization strategy
      symbol: '\$', // Adjust currency symbol as needed
    );

    if (availableTiers.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: spacing.m),
        child: Text(
          'No ticket tiers available for this selection.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    // Determine the currently selected tier ID for this ticket item.
    // This logic assumes that if a tier is selected, its ID is stored in currentTicket.baseProductId.
    // If currentTicket.baseProductId does not match any of the availableTiers' IDs,
    // it implies no tier from this list is currently selected for this specific ticket item.
    String? selectedTierId = currentTicket.baseProductId;
    if (!availableTiers.any((tier) => tier.id == selectedTierId)) {
        selectedTierId = null; 
    }


    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Ticket Tier',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(height: spacing.s),
          ...availableTiers.map((tier) {
            final priceString = currencyFormatter.format(tier.unitPriceCents / 100);
            final bool isSelected = selectedTierId == tier.id;

            return Card(
              margin: EdgeInsets.only(bottom: spacing.s),
              elevation: isSelected ? 2 : 0.5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(spacing.borderRadiusMedium),
                side: BorderSide(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.outlineVariant.withOpacity(0.5),
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: RadioListTile<String>(
                title: Text(tier.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: isSelected ? Theme.of(context).colorScheme.primary : null,
                )),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tier.descriptionHtml?.isNotEmpty ?? false) ...[
                      Html(
                        data: tier.descriptionHtml!,
                        style: {
                          'body': Style(
                            margin: Margins.all(0),
                            padding: HtmlPaddings.all(0),
                            fontSize: FontSize(Theme.of(context).textTheme.bodySmall!.fontSize!),
                            color: Theme.of(context).textTheme.bodySmall!.color,
                            lineHeight: const LineHeight(1.4),
                          ),
                          'p': Style(
                            margin: Margins.all(0),
                            padding: HtmlPaddings.all(0),
                          ),
                        },
                      ),
                      SizedBox(height: spacing.xxs),
                    ],
                    Text(
                      'Price: $priceString',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                value: tier.id,
                groupValue: selectedTierId,
                onChanged: (String? value) {
                  if (value != null) {
                    final selectedTierProduct = availableTiers.firstWhere((t) => t.id == value);
                    context.read<TicketConfigBloc>().add(TicketTierSelected(selectedTierProduct: selectedTierProduct));
                  }
                },
                activeColor: Theme.of(context).colorScheme.primary,
                controlAffinity: ListTileControlAffinity.trailing,
                contentPadding: EdgeInsets.symmetric(horizontal: spacing.m, vertical: spacing.xs),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}