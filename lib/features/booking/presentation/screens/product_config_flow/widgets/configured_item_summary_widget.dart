import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing

class ConfiguredItemSummaryWidget extends StatelessWidget {
  final ClientCartItem configuredItem;

  const ConfiguredItemSummaryWidget({super.key, required this.configuredItem});

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    final NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'en_US', // Adjust locale as needed
      symbol: '\$', // Adjust currency symbol as needed
    );

    // Calculate subtotal for this item
    int subtotalCents = configuredItem.baseProductPriceCents;
    for (final addon in configuredItem.selectedAddons) {
      subtotalCents += (addon.productPriceCents * addon.quantity);
    }

    return Card(
      margin: EdgeInsets.symmetric(vertical: spacing.m, horizontal: spacing.xs),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(spacing.borderRadiusMedium),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.7)),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ticket Summary',
              style: textTheme.titleLarge?.copyWith(color: colorScheme.primary),
            ),
            SizedBox(height: spacing.m),
            _buildSummaryRow(
              context,
              label: 'Event/Tier:',
              value: configuredItem.baseProductName,
              amount: configuredItem.baseProductPriceCents,
              currencyFormatter: currencyFormatter,
            ),
            if (configuredItem.attendeeName?.isNotEmpty == true) ...[
              SizedBox(height: spacing.s),
              _buildSummaryRow(
                context,
                label: 'Attendee:',
                value: configuredItem.attendeeName!,
              ),
            ],
            if (configuredItem.selectedAddons.isNotEmpty) ...[
              SizedBox(height: spacing.m),
              Text('Selected Add-ons:', style: textTheme.titleMedium),
              SizedBox(height: spacing.xs),
              ...configuredItem.selectedAddons.map(
                (addon) => Padding(
                  padding: EdgeInsets.only(left: spacing.m, top: spacing.xs),
                  child: _buildSummaryRow(
                    context,
                    label: '${addon.productName} (x${addon.quantity})',
                    amount: addon.productPriceCents * addon.quantity,
                    currencyFormatter: currencyFormatter,
                    isAddon: true,
                  ),
                ),
              ),
            ],
            Divider(height: spacing.l, thickness: 1),
            _buildSummaryRow(
              context,
              label: 'Subtotal for this Ticket:',
              amount: subtotalCents,
              currencyFormatter: currencyFormatter,
              isTotal: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context, {
    required String label,
    String? value,
    int? amount,
    NumberFormat? currencyFormatter,
    bool isTotal = false,
    bool isAddon = false,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.xxs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: isTotal
                  ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
                  : (isAddon ? textTheme.bodyMedium : textTheme.titleSmall),
            ),
          ),
          SizedBox(width: spacing.m),
          if (value != null && amount == null)
            Expanded(
              flex: 2,
              child: Text(
                value,
                style: textTheme.bodyLarge,
                textAlign: TextAlign.right,
              ),
            ),
          if (amount != null && currencyFormatter != null)
            Text(
              currencyFormatter.format(amount / 100),
              style: isTotal
                  ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
                  : textTheme.bodyLarge,
            ),
        ],
      ),
    );
  }
}