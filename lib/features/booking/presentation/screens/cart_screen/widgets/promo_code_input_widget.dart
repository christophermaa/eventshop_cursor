import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Corrected import for AppSpacing

/// /// A widget for users to input a promotional code and see the applied code.
/// It interacts with the [CartBloc] to apply or remove promo codes.
class PromoCodeInputWidget extends StatefulWidget {
  const PromoCodeInputWidget({super.key});

  @override
  State<PromoCodeInputWidget> createState() => _PromoCodeInputWidgetState();
}

class _PromoCodeInputWidgetState extends State<PromoCodeInputWidget> {
  final _promoCodeController = TextEditingController();

  @override
  void dispose() {
    _promoCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        final bool isPromoApplied = state.resolvedPromoCodeString != null && 
                                  state.resolvedPromoCodeString!.isNotEmpty;
        final bool isLoading = state.status == CartStatus.syncing; // Or a more specific loading state if available

        // Update text field if promo is applied externally or removed
        // This ensures consistency if the state changes not due to direct interaction here
        if (isPromoApplied && _promoCodeController.text != state.resolvedPromoCodeString) {
          // Only update if it's different to avoid interrupting user typing if they are reapplying the same code
          // For simplicity, we might just clear it or disable input when applied.
          // For now, let's keep it simple: if applied, show the applied code, not the text field for new input.
        }

        final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;

        return Padding(
          padding: EdgeInsets.symmetric(vertical: spacing.m), // Use spacing.m for medium
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Have a Promo Code?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: spacing.s), // Use spacing.s for small
              if (isPromoApplied)
                _buildAppliedPromoCodeSection(context, state, isLoading, spacing)
              else
                _buildPromoCodeInputSection(context, state, isLoading, spacing),
              
              if (state.status == CartStatus.error && (state.errorMessage?.contains('promo code') ?? false))
                Padding(
                  padding: EdgeInsets.only(top: spacing.s), // Use spacing.s for small
                  child: Text(
                    state.errorMessage!,
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppliedPromoCodeSection(BuildContext context, CartState state, bool isLoading, AppSpacing spacing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Applied: ${state.resolvedPromoCodeString}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              // Optionally display description if available and desired
              // if (state.resolvedPromoCodeDescriptionText != null && state.resolvedPromoCodeDescriptionText!.isNotEmpty)
              //   Padding(
              //     padding: EdgeInsets.only(top: spacing.xs), // Use spacing.xs for extraSmall
              //     child: Text(
              //       state.resolvedPromoCodeDescriptionText!,
              //       style: Theme.of(context).textTheme.bodySmall,
              //     ),
              //   ),
            ],
          ),
        ),
        SizedBox(width: spacing.m), // Use spacing.m for medium
        if (isLoading)
          const SizedBox(
            width: 24, 
            height: 24, 
            child: CircularProgressIndicator(strokeWidth: 2.0)
          )
        else
          TextButton(
            onPressed: () {
              context.read<CartBloc>().add(const RemovePromoCodeRequested());
            },
            child: const Text('Remove'),
          ),
      ],
    );
  }

  Widget _buildPromoCodeInputSection(BuildContext context, CartState state, bool isLoading, AppSpacing spacing) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            controller: _promoCodeController,
            decoration: InputDecoration(
              labelText: 'Promo Code',
              hintText: 'Enter your code',
              border: const OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: spacing.m, vertical: spacing.s), // Use spacing
            ),
            enabled: !isLoading,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) {
              if (_promoCodeController.text.isNotEmpty && !isLoading) {
                context.read<CartBloc>().add(ApplyPromoCodeRequested(promoCodeText: _promoCodeController.text.trim()));
              }
            },
          ),
        ),
        SizedBox(width: spacing.m), // Use spacing.m for medium
        SizedBox(
          height: 48, // Match TextFormField height approximately
          child: ElevatedButton(
            onPressed: (isLoading || _promoCodeController.text.isEmpty)
                ? null
                : () {
                    context.read<CartBloc>().add(ApplyPromoCodeRequested(promoCodeText: _promoCodeController.text.trim()));
                  },
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: spacing.l), // Use spacing.l for large
            ),
            child: isLoading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white))
                : const Text('Apply'),
          ),
        ),
      ],
    );
  }
}
