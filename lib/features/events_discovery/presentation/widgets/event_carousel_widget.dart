import 'package:flutter/material.dart';
// import 'package:eventshop_cursor/features/events_discovery/data/models/event_model.dart'; // Old
import 'package:eventshop_cursor/shared/models/event_model.dart'; // New
import 'package:eventshop_cursor/shared/widgets/events/event_card_widget.dart';
import 'package:eventshop_cursor/shared/widgets/loading/event_card_shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/navigation/route_names.dart';

/// {@template event_carousel_widget}
/// A widget that displays a horizontal, scrollable list of events.
///
/// Designed for thematic sections like "Recommended for You," "Popular Trips."
/// It aims to show multiple cards in view, especially on mobile, and adapt its
/// card sizes based on screen width. Card height should be content-driven.
/// {@endtemplate}
class EventCarouselWidget extends StatefulWidget {
  /// The title for the carousel section (e.g., "Recommended Trips").
  final String title;

  /// The list of events to display in the carousel.
  final List<EventModel> events;

  /// Indicates if the carousel is currently loading more data.
  /// If true, shimmer placeholders might be shown at the end.
  final bool isLoading;

  /// Optional callback when the user scrolls near the end of the carousel.
  /// This can be used to trigger loading more events.
  final VoidCallback? onFetchMore;

  /// Indicates if all possible events for this carousel have been loaded.
  final bool hasReachedMax;

  /// Optional callback when the title of the carousel is tapped.
  final VoidCallback? onTitleTap;

  /// If true, always use web/desktop layout (fixed card width, no mobile scaling)
  final bool forceWebLayout;
  /// If true, show extra details in carousel cards (web/desktop only)
  final bool showWebDetails;
  /// Adjustable card width for web/desktop carousel view
  final double webCardWidth;

  /// {@macro event_carousel_widget}
  const EventCarouselWidget({
    super.key,
    required this.title,
    required this.events,
    this.isLoading = false,
    this.onFetchMore,
    this.hasReachedMax = false,
    this.onTitleTap,
    this.forceWebLayout = false,
    this.showWebDetails = true,
    this.webCardWidth = 285.0, // Default web card width
  });

  @override
  State<EventCarouselWidget> createState() => _EventCarouselWidgetState();
}

class _EventCarouselWidgetState extends State<EventCarouselWidget> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollBackward = false;
  bool _canScrollForward = false;

  // --- SIZING & RESPONSIVENESS CONTROLS ---
  // Breakpoint for switching between mobile and web carousel layouts
  static const double _mobileBreakpoint = 700.0;

  // --- MOBILE CAROUSEL SIZING ---
  static const double _minCardWidthMobile = 160.0;
  static const double _maxCardWidthMobile = 240.0;
  static const double _maxMobileCardHeight = 320.0;
  static const double _estimatedContentHeightMobile = 125.0;

  // --- WEB CAROUSEL SIZING ---
  static const double _defaultWebCardWidth = 290.0; // Can be overridden by widget.webCardWidth
  static const double _maxWebCardHeight = 335.0;
  static const double _estimatedContentHeightWeb = 160.0;

  // --- SHARED ---
  static const double _imageAspectRatio = 16 / 9;
  static const int _minDesktopCardsForArrows = 3;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollButtonsAndFetchMore);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollButtonsAndFetchMore());
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateScrollButtonsAndFetchMore);
    _scrollController.dispose();
    super.dispose();
  }

  void _updateScrollButtonsAndFetchMore() {
    if (!_scrollController.hasClients || !_scrollController.position.hasContentDimensions) return;
    final position = _scrollController.position;
    final newCanScrollBackward = position.pixels > position.minScrollExtent + 10;
    final newCanScrollForward = position.pixels < position.maxScrollExtent - 10;

    if (mounted && (newCanScrollBackward != _canScrollBackward || newCanScrollForward != _canScrollForward)) {
      setState(() {
        _canScrollBackward = newCanScrollBackward;
        _canScrollForward = newCanScrollForward;
      });
    }

    if (widget.onFetchMore != null &&
        !widget.isLoading &&
        !widget.hasReachedMax &&
        position.pixels >= position.maxScrollExtent * 0.8) {
      widget.onFetchMore!();
    }
  }

  void _scrollTo(double offset) {
    _scrollController.animateTo(
      _scrollController.offset + offset,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < _mobileBreakpoint;

    if (widget.events.isEmpty && !widget.isLoading) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(builder: (context, constraints) {
      final double availableWidth = constraints.maxWidth;
      final bool isWeb = widget.forceWebLayout || !isSmallScreen;

      // --- CARD SIZING CALCULATION ---
      double cardWidth;
      double cardHeight;
      double estimatedContentHeight;
      bool showWebDetails = widget.showWebDetails && isWeb;

      if (isWeb) {
        // --- WEB SIZING LOGIC ---
        cardWidth = widget.webCardWidth; // Adjustable via widget param
        estimatedContentHeight = _estimatedContentHeightWeb;
        cardHeight = (cardWidth / _imageAspectRatio) + estimatedContentHeight;
        if (cardHeight > _maxWebCardHeight) {
          cardHeight = _maxWebCardHeight;
          // Adjust width to maintain aspect ratio, but don't exceed max height
          final double maxImageHeight = _maxWebCardHeight - estimatedContentHeight;
          cardWidth = maxImageHeight * _imageAspectRatio;
        }
      } else {
        // --- MOBILE SIZING LOGIC ---
        final double contentAreaWidth = availableWidth - (spacing.edge * 2);
        cardWidth = (contentAreaWidth - spacing.xs) / 2.1;
        cardWidth = cardWidth.clamp(_minCardWidthMobile, _maxCardWidthMobile);
        estimatedContentHeight = _estimatedContentHeightMobile;
        cardHeight = (cardWidth / _imageAspectRatio) + estimatedContentHeight;
        if (cardHeight > _maxMobileCardHeight) {
          cardHeight = _maxMobileCardHeight;
          final double maxImageHeight = _maxMobileCardHeight - estimatedContentHeight;
          cardWidth = maxImageHeight * _imageAspectRatio;
        }
      }
      // --- SHIMMER PLACEHOLDER HEIGHT ---
      final double shimmerCardHeight = cardHeight;
      final int shimmerCount = isSmallScreen ? 2 : (availableWidth / (cardWidth + spacing.xs)).ceil();
      final int itemCount = widget.isLoading && !widget.hasReachedMax
          ? widget.events.length + shimmerCount
          : widget.events.length;
      final double totalContentWidth = (itemCount * (cardWidth + spacing.xs)) - spacing.xs + (spacing.edge * 2);
      final bool showDesktopArrows = isWeb && totalContentWidth > availableWidth && widget.events.length >= _minDesktopCardsForArrows;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, 
        children: [
          Padding(
            padding: EdgeInsets.only(
                left: spacing.edge, 
                right: spacing.edge, 
                top: spacing.l, 
                bottom: spacing.m
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: InkWell(
                    onTap: widget.onTitleTap,
                    borderRadius: BorderRadius.circular(spacing.borderRadiusSmall),
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: spacing.xs, horizontal: widget.onTitleTap != null ? spacing.xs : 0),
                      child: Text(
                        widget.title,
                        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ),
                if (showDesktopArrows)
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded),
                        onPressed: _canScrollBackward
                            ? () => _scrollTo(-(cardWidth + spacing.xs) * 2)
                            : null,
                        tooltip: 'Previous', 
                        color: _canScrollBackward ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.38),
                      ),
                      SizedBox(width: spacing.xs),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios_rounded),
                        onPressed: _canScrollForward
                            ? () => _scrollTo((cardWidth + spacing.xs) * 2)
                            : null,
                        tooltip: 'Next', 
                        color: _canScrollForward ? colorScheme.primary : colorScheme.onSurface.withOpacity(0.38),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          // --- The ListView.builder below is the horizontal carousel ---
          SizedBox(
            height: cardHeight, // <-- Required for horizontal ListView!
            child: ListView.builder(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: spacing.edge - (spacing.xs / 2)), 
              itemCount: itemCount,
              itemBuilder: (context, index) {
                final isShimmer = index >= widget.events.length;
                return Container(
                  width: cardWidth, // <-- Card width is still fixed for alignment
                  margin: EdgeInsets.symmetric(horizontal: spacing.xs / 2), 
                  child: isShimmer
                      ? EventCardShimmer(
                          isInCarousel: true,
                          cardWidth: cardWidth,
                          cardHeight: shimmerCardHeight, // Only shimmer uses fixed height
                        )
                      : EventCardWidget(
                          event: widget.events[index],
                          isListView: false,
                          isInCarousel: true, // Carousel-specific styling
                          isInCarouselWeb: showWebDetails, // Show more info on web
                          isInMobileCarousel: !isWeb, // New flag for mobile carousel
                          fixedCardHeight: isWeb ? cardHeight : null, // Pass fixed height for web
                          onTap: () {
                            context.go(
                              RouteNames.eventDetailsPath(widget.events[index].slug!),
                              extra: {'source': 'discovery'},
                            );
                          },
                        ),
                );
              },
            ),
          ),
          SizedBox(height: spacing.s), 
        ],
      );
    });
  }
} 