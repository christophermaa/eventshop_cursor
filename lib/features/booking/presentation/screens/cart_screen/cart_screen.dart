import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart'; // For currency formatting - Removed as it's no longer used

import 'package:eventshop_cursor/features/booking/presentation/bloc/cart_bloc/cart_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/cart_screen/widgets/cart_item_card_widget.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:eventshop_cursor/features/booking/presentation/screens/cart_screen/widgets/promo_code_input_widget.dart'; // Added import
import 'package:eventshop_cursor/features/booking/presentation/screens/cart_screen/widgets/empty_cart_widget.dart'; // Added import
import 'package:eventshop_cursor/features/booking/presentation/screens/cart_screen/widgets/cart_summary_widget.dart'; // Added import
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart'; // Added CustomAppBar import
// TODO: Import ProductModel if needed for navigation to edit screen
// import 'package:eventshop_cursor/shared/models/product_model.dart'; 
// TODO: Import ConfigureTicketMainScreen for navigation
import 'package:eventshop_cursor/features/booking/data/repositories/ticket_config_repository.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/features/booking/presentation/screens/product_config_flow/configure_ticket_main_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  // _buildDetailRow and _formatCurrency methods removed as their functionality is now in CartSummaryWidget

  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    // final TextTheme textTheme = Theme.of(context).textTheme; // Removed as it's no longer used directly here

    return Scaffold(
      appBar: CustomAppBar(
        mobileTitleText: 'Your Cart',
        showBackButton: true,
        showCartIcon: false,
      ),
      body: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          if (state.status == CartStatus.loading && (state.currentCart?.items ?? []).isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if ((state.currentCart?.items ?? []).isEmpty) {
            return const EmptyCartWidget(); // Replaced with EmptyCartWidget
          }

          // Totals are now calculated in CartBloc and available in CartState

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.all(spacing.s),
                  itemCount: (state.currentCart?.items ?? []).length,
                  itemBuilder: (context, index) {
                    final cartItem = (state.currentCart?.items ?? [])[index];
                    return CartItemCardWidget(
                      cartItem: cartItem,
                      onEditPressed: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => BlocProvider<TicketConfigBloc>(
                            create: (context) => TicketConfigBloc(
                              repository: context.read<TicketConfigRepository>(),
                            ),
                            child: ConfigureTicketMainScreen(
                              cartItemToEdit: cartItem,
                            ),
                          ),
                        ));
                      },
                      onRemovePressed: () {
                        context.read<CartBloc>().add(RemoveItemFromCartRequested(cartItemId: cartItem.id));
                      },
                    );
                  },
                ),
              ),
              // Promo Code Input Area
              const PromoCodeInputWidget(),
              // Cart Summary and Checkout Button Area
              const CartSummaryWidget(), // Replaced with CartSummaryWidget
            ],
          );
        },
      ),
    );
  }
}
