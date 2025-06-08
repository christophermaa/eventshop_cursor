// lib/features/booking/presentation/screens/cart_screen/widgets/cart_summary_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing and TextStyles

class CartSummaryWidget extends StatelessWidget {
  const CartSummaryWidget({super.key});

  String _formatCurrency(BuildContext context, int amountCents) {
    final format = NumberFormat.simpleCurrency(locale: Localizations.localeOf(context).toString());
    return format.format(amountCents / 100);
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value, {bool isTotal = false, TextStyle? valueStyle}) {
    final textTheme = Theme.of(context).textTheme;
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: appSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: isTotal ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold) : textTheme.bodyLarge),
          Text(value, style: valueStyle ?? (isTotal ? textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold) : textTheme.bodyLarge)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;

    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        if (state.status == CartStatus.loading && state.currentCart == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.currentCart == null || state.currentCart!.items.isEmpty) {
          return const SizedBox.shrink(); // Don't show summary if cart is empty or not loaded
        }

        final vatPercentage = (state.vatRate * 100).toStringAsFixed(1);

        return Card(
          elevation: 0,
          // margin: EdgeInsets.all(appSpacing.m),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(appSpacing.borderRadiusMedium),
            side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)
          ),
          child: Padding(
            padding: EdgeInsets.all(appSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Order Summary', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                SizedBox(height: appSpacing.m),
                _buildSummaryRow(
                  context,
                  'Subtotal',
                  _formatCurrency(context, state.displaySubtotalCents),
                ),
                if (state.displayDiscountAmountCents > 0)
                  _buildSummaryRow(
                    context,
                    'Discount (${state.resolvedPromoCodeString ?? 'Promo'})',
                    '-${_formatCurrency(context, state.displayDiscountAmountCents)}',
                    valueStyle: textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.primary),
                  ),
                _buildSummaryRow(
                  context,
                  'VAT ($vatPercentage%)',
                  _formatCurrency(context, state.displayTaxAmountCents),
                ),
                const Divider(),
                _buildSummaryRow(
                  context,
                  'Grand Total',
                  _formatCurrency(context, state.displayGrandTotalCents),
                  isTotal: true,
                ),
                SizedBox(height: appSpacing.l),
                ElevatedButton(
                  onPressed: state.currentCart!.items.isEmpty
                      ? null
                      : () {
                          // TODO: Navigate to checkout
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Proceed to Checkout tapped!')),
                          );
                        },
                  child: const Text('Proceed to Checkout'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
