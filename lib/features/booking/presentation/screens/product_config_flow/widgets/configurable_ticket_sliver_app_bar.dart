import 'package:cached_network_image/cached_network_image.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// A SliverAppBar designed for the ticket configuration screen.
///
/// It displays the event image and details, collapsing into a simple
/// title bar on scroll.
class ConfigurableTicketSliverAppBar extends StatelessWidget {
  const ConfigurableTicketSliverAppBar({
    required this.product,
    super.key,
  });

  final ProductModel product;

  String _formatDateRange(DateTime? start, DateTime? end) {
    if (start == null || end == null) {
      return 'Date not available';
    }
    final DateFormat formatter = DateFormat('MMMM d');
    if (start.year == end.year && start.month == end.month && start.day == end.day) {
      return DateFormat('MMMM d, yyyy').format(start);
    }
    return '${formatter.format(start)} - ${DateFormat('MMMM d, yyyy').format(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyles = theme.textTheme;
    final appSpacing = theme.extension<AppSpacing>()!;
    const double expandedHeight = 220.0;

    return SliverAppBar(
      expandedHeight: expandedHeight,
      pinned: true,
      elevation: 0,
      backgroundColor: colorScheme.surface,
      title: Text(
        product.name,
        style: textStyles.titleLarge,
        overflow: TextOverflow.ellipsis,
      ),
      centerTitle: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Background Image
            if (product.imageUrl != null)
              CachedNetworkImage(
                imageUrl: product.imageUrl!,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(color: colorScheme.surfaceContainer),
                errorWidget: (context, url, error) =>
                    Container(color: colorScheme.surfaceContainer),
              ),
            // Gradient Overlay
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment(0, -0.5),
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
            ),
            // Content
            Positioned(
              bottom: appSpacing.l,
              left: appSpacing.l,
              right: appSpacing.l,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          style: textStyles.headlineSmall?.copyWith(color: Colors.white),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: appSpacing.xs),
                        Text(
                          _formatDateRange(product.saleStartDatetime, product.saleEndDatetime),
                          style: textStyles.bodyMedium?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: appSpacing.l),
                  if (product.imageUrl != null)
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(appSpacing.borderRadiusLarge),
                      child: CachedNetworkImage(
                        imageUrl: product.imageUrl!,
                        width: 80,
                        height: 80,
                        fit: BoxFit.cover,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
