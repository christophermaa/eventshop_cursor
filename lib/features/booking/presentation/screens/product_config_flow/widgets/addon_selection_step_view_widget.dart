import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_cart_item_model.dart';
import 'package:eventshop_cursor/features/booking/data/models/client_selected_addon_model.dart';
import 'package:eventshop_cursor/features/booking/presentation/bloc/ticket_config_bloc/ticket_config_bloc.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:collection/collection.dart';
import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';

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

    // Group addons by their type
    final groupedAddons = groupBy(availableAddons, (ProductModel addon) => addon.type);

    // Define a consistent order for categories
    final categoryOrder = [
      ProductTypeEnum.addonActivity,
      ProductTypeEnum.addonService,
      ProductTypeEnum.addonRental,
      ProductTypeEnum.addonFoodBev,
      ProductTypeEnum.merchandiseEvent,
      ProductTypeEnum.merchandiseOrg,
    ];

    // Get the keys from the map and sort them according to the desired order
    final sortedCategories = groupedAddons.keys.toList()
      ..sort((a, b) {
        int indexA = categoryOrder.indexOf(a);
        int indexB = categoryOrder.indexOf(b);
        if (indexA == -1) indexA = categoryOrder.length; // put unknown categories at the end
        if (indexB == -1) indexB = categoryOrder.length;
        return indexA.compareTo(indexB);
      });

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
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedCategories.length,
            separatorBuilder: (context, index) => SizedBox(height: spacing.l),
            itemBuilder: (context, index) {
              final category = sortedCategories[index];
              final addons = groupedAddons[category]!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: spacing.xs, bottom: spacing.s),
                    child: Text(
                      category.displayName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: addons.length,
                    separatorBuilder: (context, index) => SizedBox(height: spacing.s),
                    itemBuilder: (context, addonIndex) {
                      final addonProduct = addons[addonIndex];
                      final selectedAddon = currentTicket.selectedAddons.firstWhere(
                        (sa) => sa.productId == addonProduct.id,
                        orElse: () => ClientSelectedAddon.empty(),
                      );
                      final bool isSelected = selectedAddon.productId.isNotEmpty;

                      return _AddonCard(
                        spacing: spacing,
                        addonProduct: addonProduct,
                        isSelected: isSelected,
                        currencyFormatter: currencyFormatter,
                        selectedAddon: selectedAddon,
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AddonCard extends StatelessWidget {
  const _AddonCard({
    required this.spacing,
    required this.addonProduct,
    required this.isSelected,
    required this.currencyFormatter,
    required this.selectedAddon,
  });

  final AppSpacing spacing;
  final ProductModel addonProduct;
  final bool isSelected;
  final NumberFormat currencyFormatter;
  final ClientSelectedAddon selectedAddon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final cardContent = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: spacing.m, top: spacing.m, bottom: spacing.m, right: spacing.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      addonProduct.name,
                      style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (addonProduct.descriptionHtml?.isNotEmpty ?? false) ...[
                      SizedBox(height: spacing.xxs),
                      Html(
                        data: addonProduct.descriptionHtml!,
                        style: {
                          'body': Style(
                            margin: Margins.all(0),
                            padding: HtmlPaddings.all(0),
                            fontSize: FontSize(textTheme.bodySmall!.fontSize!),
                            color: textTheme.bodySmall!.color,
                            lineHeight: const LineHeight(1.4),
                            maxLines: 2,
                            textOverflow: TextOverflow.ellipsis,
                          ),
                          'p': Style(margin: Margins.all(0), padding: HtmlPaddings.all(0)),
                        },
                      ),
                    ],
                    SizedBox(height: spacing.xs),
                    Text(
                      'Price: ${currencyFormatter.format(addonProduct.unitPriceCents / 100)}',
                      style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            if (addonProduct.imageUrl != null && addonProduct.imageUrl!.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: spacing.m, bottom: spacing.m, right: spacing.m),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(spacing.borderRadiusMedium),
                    child: Image.network(
                      addonProduct.imageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator.adaptive());
                      },
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: colorScheme.surfaceVariant.withOpacity(0.3),
                        child: Icon(Icons.image_not_supported_outlined, size: 40, color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ),
              )
            else
              // Reserve space to align cards with and without images
              SizedBox(width: spacing.m + 80 + spacing.s),
          ],
        ),
        if (isSelected)
          Padding(
            padding: EdgeInsets.only(left: spacing.m, right: spacing.m, bottom: spacing.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Quantity:', style: textTheme.bodyMedium),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline),
                      iconSize: 22,
                      color: colorScheme.primary,
                      onPressed: selectedAddon.quantity > 1
                          ? () {
                              context.read<TicketConfigBloc>().add(
                                    AddonQuantityChangedForCurrentTicket(
                                      addonProductId: addonProduct.id,
                                      newQuantity: selectedAddon.quantity - 1,
                                    ),
                                  );
                            }
                          : null,
                    ),
                    Text('${selectedAddon.quantity}', style: textTheme.bodyLarge),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      iconSize: 22,
                      color: colorScheme.primary,
                      onPressed: () {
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
    );

    return Card(
      elevation: isSelected ? 1 : 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(spacing.borderRadiusMedium),
        side: BorderSide(
          color: isSelected ? colorScheme.primary : colorScheme.outlineVariant.withOpacity(0.5),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () {
          if (isSelected) {
            context.read<TicketConfigBloc>().add(AddonRemovedFromCurrentTicket(addonProductId: addonProduct.id));
          } else {
            final newSelectedAddon = ClientSelectedAddon(
              productId: addonProduct.id,
              productName: addonProduct.name,
              productPriceCents: addonProduct.unitPriceCents,
              quantity: 1,
            );
            context.read<TicketConfigBloc>().add(AddonAddedToCurrentTicket(addon: newSelectedAddon));
          }
        },
        child: cardContent,
      ),
    );
  }
}