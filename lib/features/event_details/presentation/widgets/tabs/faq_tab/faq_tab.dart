import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/faq/faq_bloc.dart';
import 'package:eventshop_cursor/shared/models/faq_model.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:eventshop_cursor/core/config/app_constants.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // Added for AppSpacing

/// Wrap this around your tab to ensure FAQ loading is triggered only once per eventId.
/// Loads the FAQ tab content and triggers FAQ loading only once per eventId.
class FaqTabLoader extends StatelessWidget {
  final String eventId;
  const FaqTabLoader({Key? key, required this.eventId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // The FaqBloc is now expected to be provided by EventDetailScreen and
    // have FaqRequested dispatched there.
    return BlocBuilder<FaqBloc, FaqState>(
      builder: (context, state) {
        print('FaqTabLoader received state: $state');
        return _FaqTab();
      },
    );
  }
}


class _FaqTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FaqBloc, FaqState>(
      builder: (context, state) {
        print('_FaqTab received state: $state'); // Added logging

        if (state is FaqLoading) {
          // Show shimmer effect while loading FAQs
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(3, (index) =>
                Shimmer.fromColors(
                  baseColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  highlightColor: Theme.of(context).colorScheme.surface,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 8.0),
                    width: double.infinity,
                    height: 48, // Standard height for shimmer list item
                    decoration: BoxDecoration(
                      color: Colors.white, // Placeholder for shimmer
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
          );
        } else if (state is FaqError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
              child: Text(
                'Failed to load FAQs: ${state.message}. Please try again later.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error),
                textAlign: TextAlign.center,
              ),
            ),
          );
        } else if (state is FaqLoaded) {
          final faqs = state.faqs;
          if (faqs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
                child: Text(
                  'No FAQs available for this event yet.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          // Simplified UI using ListView and ExpansionTile
          final appSpacing = Theme.of(context).extension<AppSpacing>();
          final double horizontalPadding = appSpacing?.m ?? AppConstants.defaultPadding;
          final double verticalPadding = appSpacing?.s ?? AppConstants.defaultPadding / 2;

          return ListView.builder(
            padding: EdgeInsets.symmetric(vertical: verticalPadding, horizontal: horizontalPadding / 2), // Outer padding for the list
            itemCount: faqs.length,
            itemBuilder: (context, index) {
              final FaqModel faq = faqs[index]; // Explicitly typed
              final textTheme = Theme.of(context).textTheme;
              final colorScheme = Theme.of(context).colorScheme;

              return Card(
                margin: EdgeInsets.symmetric(horizontal: horizontalPadding / 2, vertical: verticalPadding / 4),
                elevation: 0.5,
                color: colorScheme.surfaceContainerLowest,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(appSpacing?.borderRadiusMedium ?? AppConstants.defaultBorderRadius),
                  // side: BorderSide(color: colorScheme.outlineVariant, width: 0.5), // Optional subtle border for card
                ),
                child: ExpansionTile(
                  iconColor: colorScheme.onSurfaceVariant,
                  collapsedIconColor: colorScheme.onSurfaceVariant,
                  textColor: colorScheme.onSurface,
                  collapsedTextColor: colorScheme.onSurface,
                  backgroundColor: Colors.transparent, // Card provides background
                  collapsedBackgroundColor: Colors.transparent,
                  tilePadding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding * 0.5),
                  childrenPadding: EdgeInsets.only(left: horizontalPadding, right: horizontalPadding, bottom: horizontalPadding),
                  shape: const Border(), // Removes internal top/bottom borders when expanded
                  collapsedShape: const Border(), // Removes internal top/bottom borders when collapsed
                  title: Text(
                    faq.question,
                    style: textTheme.titleMedium?.copyWith(color: colorScheme.onSurface), // Ensure primary text color for question
                  ),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Html(
                      data: faq.answerHtml,
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          fontSize: FontSize(textTheme.bodyMedium?.fontSize ?? 14),
                          color: colorScheme.onSurfaceVariant, // Slightly muted for answer body
                          lineHeight: LineHeight.em(1.5), // Improved readability
                        ),
                        "p": Style(
                          margin: Margins.only(bottom: verticalPadding), // Spacing between paragraphs
                          fontSize: FontSize(textTheme.bodyMedium?.fontSize ?? 14),
                          color: colorScheme.onSurfaceVariant,
                          lineHeight: LineHeight.em(1.5),
                        ),
                        "h1": Style.fromTextStyle(textTheme.titleLarge!.copyWith(color: colorScheme.onSurface)),
                        "h2": Style.fromTextStyle(textTheme.titleMedium!.copyWith(color: colorScheme.onSurface)),
                        "h3": Style.fromTextStyle(textTheme.titleSmall!.copyWith(color: colorScheme.onSurface)),
                        "h4": Style.fromTextStyle(textTheme.bodyLarge!.copyWith(color: colorScheme.onSurface, fontWeight: FontWeight.bold)),
                        "h5": Style.fromTextStyle(textTheme.bodyMedium!.copyWith(color: colorScheme.onSurface, fontWeight: FontWeight.bold)),
                        "h6": Style.fromTextStyle(textTheme.bodySmall!.copyWith(color: colorScheme.onSurface, fontWeight: FontWeight.bold)),
                        "a": Style(
                          color: colorScheme.primary,
                          textDecoration: TextDecoration.underline,
                        ),
                        "li": Style(
                           lineHeight: LineHeight.em(1.5),
                           fontSize: FontSize(textTheme.bodyMedium?.fontSize ?? 14),
                        ),
                        // Add more styles for ul, ol, strong, em etc. as needed
                      },
                    ),
                  ],
                ),
              );
            },
          );
        }
        // Fallback for FaqInitial or other unhandled states
        print('_FaqTab: Reached fallback, returning SizedBox.shrink() for state: $state');
        return const SizedBox.shrink();
      },
    );
  }
}