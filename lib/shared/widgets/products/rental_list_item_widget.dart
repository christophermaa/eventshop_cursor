import 'package:flutter/material.dart';
import 'package:eventshop_cursor/shared/models/product_model.dart';
import 'package:eventshop_cursor/core/config/app_constants.dart';
import 'package:eventshop_cursor/core/utils/format_price_util.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:html/parser.dart' as html_parser;

/// Helper to parse HTML string to plain text for inline RichText description.
class HtmlParser {
  static String parsePlainText(String html) {
    return html_parser.parse(html).body?.text ?? html;
  }
}

/// Displays a single rental product in a modern M3 card or list tile.
class RentalListItemWidget extends StatelessWidget {
  final ProductModel product;
  const RentalListItemWidget({Key? key, required this.product}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final rentalPeriod = product.metadata?['rentalPeriod'] as String?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 0.0),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
            onTap: () {}, // TODO: Implement navigation
            child: Container(
              constraints: const BoxConstraints(minHeight: 80, maxHeight: 112),
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 0.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Expanded text/info
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 8.0, right: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            product.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          if (product.descriptionHtml != null && product.descriptionHtml!.isNotEmpty)
                            Builder(
                              builder: (context) {
                                final priceText = FormatPriceUtil.format(product.unitPriceCents, product.currency);
                                return LayoutBuilder(
                                  builder: (context, constraints) {
                                    return RichText(
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      text: TextSpan(
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.2),
                                        children: [
                                          TextSpan(
                                            text: HtmlParser.parsePlainText(product.descriptionHtml!),
                                            style: Theme.of(context).textTheme.bodyMedium,
                                          ),
                                          TextSpan(
                                            text: '  $priceText',
                                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                              color: Theme.of(context).colorScheme.primary,
                                              fontWeight: FontWeight.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            )
                          else if (rentalPeriod != null)
                            Text(rentalPeriod, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  ),
                  // Image (fills card height, 1:1)
                  SizedBox(
                    width: 88,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                product.imageUrl!,
                                fit: BoxFit.cover,
                                semanticLabel: '${product.name} image',
                                errorBuilder: (context, error, stackTrace) => const Icon(Icons.pedal_bike, size: 56, semanticLabel: 'Rental icon'),
                              ),
                            )
                          : const Icon(Icons.pedal_bike, size: 56, semanticLabel: 'Rental icon'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

      ],
    );
  }
}
