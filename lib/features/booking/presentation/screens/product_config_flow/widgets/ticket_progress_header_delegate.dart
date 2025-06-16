import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// A delegate for creating a sticky header that shows ticket configuration progress.
///
/// This is used to keep the 'Ticket X of Y' navigator visible while scrolling.
class TicketProgressHeaderDelegate extends SliverPersistentHeaderDelegate {
  const TicketProgressHeaderDelegate({
    required this.currentTicketIndex,
    required this.totalTickets,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentTicketIndex;
  final int totalTickets;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  double get minExtent => 60.0;

  @override
  double get maxExtent => 60.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textStyles = theme.textTheme;
    final appSpacing = theme.extension<AppSpacing>()!;

    return Container(
      color: colorScheme.surface.withOpacity(0.95),
      padding: EdgeInsets.symmetric(horizontal: appSpacing.edge),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: currentTicketIndex > 0 ? onPrevious : null,
            color: colorScheme.primary,
            tooltip: 'Previous Ticket',
          ),
          Text(
            'Ticket ${currentTicketIndex + 1} of $totalTickets',
            style: textStyles.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: currentTicketIndex < totalTickets - 1 ? onNext : null,
            color: colorScheme.primary,
            tooltip: 'Next Ticket',
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant TicketProgressHeaderDelegate oldDelegate) {
    return oldDelegate.currentTicketIndex != currentTicketIndex ||
        oldDelegate.totalTickets != totalTickets ||
        oldDelegate.onPrevious != onPrevious ||
        oldDelegate.onNext != onNext;
  }
}
