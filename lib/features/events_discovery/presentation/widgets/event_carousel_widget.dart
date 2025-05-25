import 'package:flutter/material.dart';
// import 'package:eventshop_cursor/features/events_discovery/data/models/event_model.dart'; // Old
import 'package:eventshop_cursor/shared/models/event_model.dart'; // New
import 'package:eventshop_cursor/shared/widgets/event_card_widget.dart';
import 'package:eventshop_cursor/shared/widgets/event_card_shimmer.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart'; // For AppSpacing
import 'package:go_router/go_router.dart';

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

  /// {@macro event_carousel_widget}
  const EventCarouselWidget({
    super.key,
    required this.title,
    required this.events,
    this.isLoading = false,
    this.onFetchMore,
    this.hasReachedMax = false,
    this.onTitleTap,
  });

  @override
  State<EventCarouselWidget> createState() => _EventCarouselWidgetState();
}

class _EventCarouselWidgetState extends State<EventCarouselWidget> {
  final ScrollController _scrollController = ScrollController();
  bool _canScrollBackward = false;
  bool _canScrollForward = false;

  // Desktop card width remains as per user setting.
  static const double _desktopCardWidth = 325.0;
  // Aspect ratio is less critical now as height will be intrinsic, but can guide shimmer.
  // static const double _cardAspectRatio = 1.10; 
  static const int _minDesktopCardsForArrows = 3; 
  static const double _mobileBreakpoint = 700.0;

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
      double cardWidth;

      if (isSmallScreen) {
        final double contentAreaWidth = availableWidth - (spacing.edge * 2);
        cardWidth = (contentAreaWidth - spacing.xs) / 2.1;
        cardWidth = cardWidth.clamp(160.0, 240.0);
      } else {
        cardWidth = _desktopCardWidth;
      }
      
      // Height is now determined by content, but shimmer needs a sensible default.
      // Using a typical aspect ratio for shimmer, e.g., 3:4 or similar to old EventCard
      final double shimmerCardHeight = cardWidth / 0.9; // (width / height = 0.9 implies height = width / 0.9)

      final int shimmerCount = isSmallScreen ? 2 : (availableWidth / (cardWidth + spacing.xs)).ceil();
      final int itemCount = widget.isLoading && !widget.hasReachedMax
          ? widget.events.length + shimmerCount
          : widget.events.length;

      final double totalContentWidth = (itemCount * (cardWidth + spacing.xs)) - spacing.xs + (spacing.edge * 2);
      final bool showDesktopArrows = !isSmallScreen && totalContentWidth > availableWidth && widget.events.length >= _minDesktopCardsForArrows;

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
          // Removed IntrinsicHeight. ListView.builder will allow children to size themselves vertically.
          SizedBox(
            height: shimmerCardHeight,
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
                  width: cardWidth,
                  margin: EdgeInsets.symmetric(horizontal: spacing.xs / 2), 
                  child: isShimmer
                      ? EventCardShimmer(isInCarousel: true, cardWidth: cardWidth, cardHeight: shimmerCardHeight) 
                      : EventCardWidget(
                          event: widget.events[index],
                          onTap: () => context.push('/event-details/${widget.events[index].id}'),
                          isListView: false,
                          isInCarousel: true, 
                        ),
                );
              },
            ),
          ),
          SizedBox(height: spacing.m), 
        ],
      );
    });
  }
} 