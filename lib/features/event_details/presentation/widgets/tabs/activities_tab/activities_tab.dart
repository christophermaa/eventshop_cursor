import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/product/product_bloc.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/product/product_event.dart';
import 'package:eventshop_cursor/features/event_details/presentation/bloc/product/product_state.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/shared/widgets/products/activity_list_item_widget.dart';
import 'package:eventshop_cursor/shared/widgets/products/rental_list_item_widget.dart';
import 'package:eventshop_cursor/shared/widgets/products/service_list_item_widget.dart';
import 'package:eventshop_cursor/shared/widgets/products/merchandise_list_item_widget.dart';

import 'package:eventshop_cursor/shared/models/enum/product_type_enum.dart';

/// {@template activities_tab}
/// Displays all activities, rentals, services, and merchandise for an event, grouped by type.
/// Uses shared product widgets for each product type.
/// This widget is read-only and does not handle selection or cart logic.
/// {@endtemplate}
class ActivitiesTab extends StatefulWidget {
  /// The full event detail model containing all products.
  final EventModel event;
  const ActivitiesTab({Key? key, required this.event}) : super(key: key);

  @override
  _ActivitiesTabState createState() => _ActivitiesTabState();
}

class _ActivitiesTabState extends State<ActivitiesTab> {

  @override
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Dispatch event to load products when the widget's dependencies change,
    // or if it's the initial load. This is generally safer than initState for BlocProvider.of.
    final productBloc = BlocProvider.of<ProductBloc>(context);
    // A more robust check might involve comparing current eventId with a previously loaded one in the BLoC state.
    // For now, we ensure it's dispatched if not already successfully loaded for this specific event.
    if (!(productBloc.state is ProductLoadSuccess && (productBloc.state as ProductLoadSuccess).allProducts.isNotEmpty && (productBloc.state as ProductLoadSuccess).allProducts.first.eventId == widget.event.id)) {
       productBloc.add(LoadProductsRequested(widget.event.id));
    }
  }

  Widget build(BuildContext context) {
    Widget _buildSectionWidget(String title, List<ProductModel> products, ProductTypeEnum type) {
      if (products.isEmpty) return const SizedBox.shrink();
      
      List<Widget> childrenWidgets = [];
      switch (type) {
        case ProductTypeEnum.addonActivity:
          childrenWidgets = products.map((p) => ActivityListItemWidget(product: p)).toList();
          break;
        case ProductTypeEnum.addonRental:
          childrenWidgets = products.map((p) => RentalListItemWidget(product: p)).toList();
          break;
        case ProductTypeEnum.addonService:
          childrenWidgets = products.map((p) => ServiceListItemWidget(product: p)).toList();
          break;
        case ProductTypeEnum.merchandiseEvent:
        case ProductTypeEnum.merchandiseOrg:
          childrenWidgets = products.map((p) => MerchandiseListItemWidget(product: p)).toList();
          break;
        default:
          // Handle other types or ignore
          break;
      }

      if (childrenWidgets.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0, bottom: 4.0),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          ...childrenWidgets,
          const SizedBox(height: 24),
          const Divider(height: 32, thickness: 1),
        ],
      );
    }

    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        if (state is ProductLoadInProgress) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ProductLoadFailure) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                state.errorMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        if (state is ProductLoadSuccess) {
          if (state.allProducts.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'No activities, rentals, services, or merchandise available for this event.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final categorized = state.categorizedProducts;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionWidget('Activities', categorized[ProductTypeEnum.addonActivity] ?? [], ProductTypeEnum.addonActivity),
                _buildSectionWidget('Rentals', categorized[ProductTypeEnum.addonRental] ?? [], ProductTypeEnum.addonRental),
                _buildSectionWidget('Services', categorized[ProductTypeEnum.addonService] ?? [], ProductTypeEnum.addonService),
                _buildSectionWidget('Merchandise', [
                  ...(categorized[ProductTypeEnum.merchandiseEvent] ?? []),
                  ...(categorized[ProductTypeEnum.merchandiseOrg] ?? []),
                ], ProductTypeEnum.merchandiseEvent), // Use one type for widget mapping
              ],
            ),
          );
        }
        return const Center(child: Text('Please wait...')); // Initial or unexpected state
      },
    );

  }
}
