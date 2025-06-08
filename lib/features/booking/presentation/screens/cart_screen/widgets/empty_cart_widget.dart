// lib/features/booking/presentation/screens/cart_screen/widgets/empty_cart_widget.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Added for navigation
import 'package:eventshop_cursor/core/navigation/route_names.dart'; // Added for RouteNames
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing and TextStyles

class EmptyCartWidget extends StatelessWidget {
  const EmptyCartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(appSpacing.l), // Was space24
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.onSurfaceVariant, // Updated color
            ),
            SizedBox(height: appSpacing.l), // Was space24
            Text(
              'Your Cart is Empty',
              style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: appSpacing.s), // Was space12
            Text(
              'Looks like you haven\'t added anything to your cart yet. Explore our events and find something exciting!',
              style: textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant), // Updated color
              textAlign: TextAlign.center,
            ),
            SizedBox(height: appSpacing.xl), // Was space32
            ElevatedButton(
              onPressed: () {
                context.go(RouteNames.discovery);
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: appSpacing.xl, vertical: appSpacing.m), // Was space32 and space16
              ),
              child: Text('Explore Events', style: textTheme.labelLarge),
            ),
          ],
        ),
      ),
    );
  }
}
