import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:eventshop_cursor/shared/models/event_model.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';
import 'dart:async';

/// {@template hero_section_widget}
/// A widget to display one or more featured events in a prominent "hero" section.
/// If multiple events are provided, they are shown in a PageView with automatic scrolling.
///
/// It showcases a single event with a large background image, title,
/// short description, and a call-to-action button. This widget does not
/// display the price.
/// {@endtemplate}
class HeroSectionWidget extends StatefulWidget {
  /// The featured event(s) to display. If a single event is provided, wrap in a list.
  final List<EventModel> events;

  /// {@macro hero_section_widget}
  HeroSectionWidget({
    Key? key,
    required EventModel event,
  })  : events = [event],
        super(key: key);

  /// Alternate constructor for multiple events.
  const HeroSectionWidget.multiple({
    Key? key,
    required this.events,
  }) : super(key: key);

  @override
  State<HeroSectionWidget> createState() => _HeroSectionWidgetState();
}

class _HeroSectionWidgetState extends State<HeroSectionWidget> {
  // --- Hero text and dots spacing constants (adjust here for all layouts) ---
  static const double textTopPadding = 0; // Padding above title (inside card)
  static const double textBottomPadding = 0; // Padding below description (inside card)
  static const double textToDotsSpacing = 12; // Space between description and navigation dots
  static const double textLeftRightInset = 12; // Horizontal padding for text/dots in card
  static const double textBottomInsetSingle = 24; // Distance from card bottom to text/dots in single card
  static const double textBottomInsetMulti = 0; // Distance from card bottom to text in multi-card

  late final PageController _pageController;
  int _currentPage = 0;
  Timer? _autoScrollTimer;

  // --- Max number of featured events to show ---
  static const int maxFeaturedEvents = 5; // <-- Change this for more/less featured events
  static const Duration autoScrollDuration = Duration(seconds: 10); // <-- Change scroll interval here

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    if (widget.events.length > 1) {
      _startAutoScroll();
    }
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = Timer.periodic(autoScrollDuration, (timer) {
      if (!mounted) return;
      final nextPage = (_currentPage + 1) % widget.events.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = widget.events.take(maxFeaturedEvents).toList();
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    // --- Responsive Layout: Step 1 & 2 ---
    // Step 1: Set a max height for the hero section (adjustable)
    const double maxHeroHeight = 360; // <-- Change this for max hero height
    const double desktopBreakpoint = 1200; // <-- Use app constant if available
    const int desktopCardsPerPage = 2; // <-- Change to 2 or 3 for more/less side-by-side cards
    final double horizontalPadding = spacing.edge; // Use app spacing for consistent margins

    return LayoutBuilder(
      builder: (context, constraints) {
        final double screenWidth = constraints.maxWidth;
        final bool isWide = screenWidth >= desktopBreakpoint;
        final double heroHeight = screenWidth / (16 / 9);
        final double actualHeight = heroHeight > maxHeroHeight ? maxHeroHeight : heroHeight;
        final double heroWidth = actualHeight * (16 / 9);

        // --- Responsive: Only show 2 cards per page if there's enough width ---
        int cardsPerPage = 1;
        double minCardWidth = heroWidth; // Minimum width for a hero card (adjust as needed)
        double totalRequiredWidth = minCardWidth * desktopCardsPerPage + horizontalPadding * 2 + spacing.l;
        if (isWide && screenWidth >= totalRequiredWidth) {
          cardsPerPage = desktopCardsPerPage;
        }
        final int pageCount = (events.length / cardsPerPage).ceil();

        if (cardsPerPage > 1 && events.length > 1) {
          // --- Multi-card carousel for wide screens ---
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: actualHeight + spacing.m * 2,
                child: PageView.builder(
                  itemCount: pageCount,
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, pageIndex) {
                    final start = pageIndex * cardsPerPage;
                    final end = (start + cardsPerPage).clamp(0, events.length);
                    final pageEvents = events.sublist(start, end);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(pageEvents.length, (i) {
                        final event = pageEvents[i];
                        String displayDescription = event.shortSummary?.trim() ?? '';
                        if (displayDescription.isEmpty && event.descriptionHtml != null) {
                          displayDescription = event.descriptionHtml!
                              .replaceAll(RegExp(r'<[^>]*>|&nbsp;'), ' ')
                              .replaceAll(RegExp(r'\s+'), ' ')
                              .trim();
                          const maxLength = 150;
                          if (displayDescription.length > maxLength) {
                            displayDescription = '${displayDescription.substring(0, maxLength)}...';
                          }
                        }
                        return Container(
                          width: heroWidth,
                          margin: EdgeInsets.symmetric(horizontal: spacing.l / 2),
                          child: Material(
                            elevation: 4.0,
                            color: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                if (event.slug.isNotEmpty) {
                                  context.go(
                                    RouteNames.eventDetailsPath(event.slug),
                                    extra: {'source': 'discovery-hero'},
                                  );
                                }
                              },
                              child: AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Stack(
                                  children: [
                                    if (event.mainImageUrl != null && event.mainImageUrl!.isNotEmpty)
                                      Positioned.fill(
                                        child: CachedNetworkImage(
                                          imageUrl: event.mainImageUrl!,
                                          fit: BoxFit.cover,
                                          placeholder: (context, url) => Container(
                                            color: colorScheme.surfaceContainerHighest,
                                            child: Center(child: CircularProgressIndicator(color: colorScheme.primary)),
                                          ),
                                          errorWidget: (context, url, error) => Container(
                                            color: colorScheme.surfaceContainerHighest,
                                            child: Icon(Icons.broken_image_rounded, size: spacing.iconSizeLarge, color: colorScheme.errorContainer),
                                          ),
                                        ),
                                      )
                                    else
                                      Positioned.fill(
                                        child: Container(
                                          color: colorScheme.surfaceContainerHighest,
                                          child: Icon(Icons.image_outlined, size: spacing.iconSizeLarge, color: colorScheme.onSurfaceVariant.withOpacity(0.5)),
                                        ),
                                      ),
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.black.withOpacity(0.7),
                                              Colors.black.withOpacity(0.5),
                                              Colors.transparent,
                                            ],
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                            stops: const [0.0, 0.4, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      left: spacing.cardPadding,
                                      right: spacing.cardPadding,
                                      bottom: spacing.cardPadding,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          // --- Hero Title ---
                                          Text(
                                            event.title,
                                            style: textTheme.headlineSmall?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                              shadows: [
                                                Shadow(
                                                  blurRadius: 4.0,
                                                  color: Colors.black.withOpacity(0.5),
                                                  offset: const Offset(1.0, 1.0),
                                                ),
                                              ]
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          if (displayDescription.isNotEmpty)
                                            // --- Description with bottom padding for spacing to dots ---
                                            Padding(
                                              padding: EdgeInsets.only(top: spacing.s, bottom: textToDotsSpacing),
                                              child: Text(
                                                displayDescription,
                                                style: textTheme.bodyMedium?.copyWith(
                                                  color: Colors.white.withOpacity(0.9),
                                                  shadows: [
                                                    Shadow(
                                                      blurRadius: 2.0,
                                                      color: Colors.black.withOpacity(0.7),
                                                      offset: const Offset(1.0, 1.0),
                                                    ),
                                                  ]
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              // --- Page indicator dots for multi-card carousel (now below the cards) ---
              if (pageCount > 1) ...[
                SizedBox(height: spacing.l),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(pageCount, (index) =>
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () {
                          _pageController.animateToPage(
                            index,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOut,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == index ? 16 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primary.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        }

        // --- Step 1: Single hero card, centered with max height and consistent margins ---
        return SizedBox(
          height: actualHeight + spacing.m * 2,
          child: Stack(
            children: [
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: SizedBox(
                    height: actualHeight,
                    width: heroWidth > screenWidth ? screenWidth - horizontalPadding * 2 : heroWidth,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: events.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        final event = events[index];
                        String displayDescription = event.shortSummary?.trim() ?? '';
                        if (displayDescription.isEmpty && event.descriptionHtml != null) {
                          displayDescription = event.descriptionHtml!
                              .replaceAll(RegExp(r'<[^>]*>|&nbsp;'), ' ')
                              .replaceAll(RegExp(r'\s+'), ' ')
                              .trim();
                          const maxLength = 150;
                          if (displayDescription.length > maxLength) {
                            displayDescription = '${displayDescription.substring(0, maxLength)}...';
                          }
                        }
                        return Material(
                          elevation: 4.0,
                          color: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(spacing.borderRadiusLarge),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () {
                              if (event.slug.isNotEmpty) {
                                context.go(
                                  RouteNames.eventDetailsPath(event.slug),
                                  extra: {'source': 'discovery-hero'},
                                );
                              }
                            },
                            child: AspectRatio(
                              aspectRatio: 16 / 9,
                              child: Stack(
                                children: [
                                  if (event.mainImageUrl != null && event.mainImageUrl!.isNotEmpty)
                                    Positioned.fill(
                                      child: CachedNetworkImage(
                                        imageUrl: event.mainImageUrl!,
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => Container(
                                          color: colorScheme.surfaceContainerHighest,
                                          child: Center(child: CircularProgressIndicator(color: colorScheme.primary)),
                                        ),
                                        errorWidget: (context, url, error) => Container(
                                          color: colorScheme.surfaceContainerHighest,
                                          child: Icon(Icons.broken_image_rounded, size: spacing.iconSizeLarge, color: colorScheme.errorContainer),
                                        ),
                                      ),
                                    )
                                  else
                                    Positioned.fill(
                                      child: Container(
                                        color: colorScheme.surfaceContainerHighest,
                                        child: Icon(Icons.image_outlined, size: spacing.iconSizeLarge, color: colorScheme.onSurfaceVariant.withOpacity(0.5)),
                                      ),
                                    ),
                                  Positioned.fill(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            Colors.black.withOpacity(0.7),
                                            Colors.black.withOpacity(0.5),
                                            Colors.transparent,
                                          ],
                                          begin: Alignment.bottomCenter,
                                          end: Alignment.topCenter,
                                          stops: const [0.0, 0.4, 1.0],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: textBottomInsetSingle,
                                    left: textLeftRightInset,
                                    right: textLeftRightInset,
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        // --- Hero Title ---
                                        Text(
                                          event.title,
                                          style: textTheme.headlineSmall?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            shadows: [
                                              Shadow(
                                                blurRadius: 4.0,
                                                color: Colors.black.withOpacity(0.5),
                                                offset: const Offset(1.0, 1.0),
                                              ),
                                            ]
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        if (displayDescription.isNotEmpty) ...[
                                          SizedBox(height: spacing.s),
                                          Text(
                                            displayDescription,
                                            style: textTheme.bodyMedium?.copyWith(
                                              color: Colors.white.withOpacity(0.9),
                                               shadows: [
                                                Shadow(
                                                  blurRadius: 2.0,
                                                  color: Colors.black.withOpacity(0.7),
                                                  offset: const Offset(1.0, 1.0),
                                                ),
                                              ]
                                            ),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (events.length > 1)
                Positioned(
                  bottom: 22,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(events.length, (index) =>
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            _pageController.animateToPage(
                              index,
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: _currentPage == index ? 16 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _currentPage == index
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.primary.withOpacity(0.4),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
} 