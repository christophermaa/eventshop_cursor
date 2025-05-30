import 'package:flutter/material.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import '../../../../../../../shared/models/trip_details_model.dart';

/// A section to display other miscellaneous trip details like age, group size, and private booking.
class OtherTripDetailsSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates an [OtherTripDetailsSection].
  const OtherTripDetailsSection({super.key, required this.tripDetails});

  Widget _buildDetailTile(BuildContext context, IconData icon, String title, String? value) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return ListTile(
      leading: Icon(icon, color: colorScheme.secondary),
      title: Text(title, style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      subtitle: Text(value, style: textTheme.bodyMedium),
      contentPadding: EdgeInsets.symmetric(horizontal: spacing.s, vertical: spacing.xxs),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final spacing = theme.extension<AppSpacing>()!;

    List<Widget> items = [];

    // Min Age Requirement
    if (tripDetails.minAgeRequirement != null) {
      items.add(_buildDetailTile(context, Icons.person_outline, 'Minimum Age', '${tripDetails.minAgeRequirement} years'));
    }

    // Group Size
    String groupSizeValue = '';
    if (tripDetails.minGroupSize != null && tripDetails.maxGroupSize != null) {
      groupSizeValue = 'Min: ${tripDetails.minGroupSize}, Max: ${tripDetails.maxGroupSize}';
    } else if (tripDetails.minGroupSize != null) {
      groupSizeValue = 'Min: ${tripDetails.minGroupSize}';
    } else if (tripDetails.maxGroupSize != null) {
      groupSizeValue = 'Max: ${tripDetails.maxGroupSize}';
    }
    if (groupSizeValue.isNotEmpty) {
        items.add(_buildDetailTile(context, Icons.group_outlined, 'Group Size', groupSizeValue));
    }

    // Private Booking
    // Only show if private booking is possible, or if you want to explicitly state 'No'.
    // For now, showing 'Yes' if true, and not showing the item if false or null.
    // if (tripDetails.privateBookingPossible) { 
    //   items.add(_buildDetailTile(context, Icons.lock_outline, 'Private Booking', 'Available'));
    // }
    // Let's show Yes/No for clarity as per original logic
    items.add(_buildDetailTile(context, Icons.lock_outline, 'Private Booking', tripDetails.privateBookingPossible ? 'Yes' : 'No'));


    if (items.where((item) => item is! SizedBox).isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: spacing.s, top: spacing.m, bottom: spacing.xs),
          child: Text(
            'Additional',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: colorScheme.primary),
          ),
        ),
        Card(
          margin: EdgeInsets.symmetric(vertical: spacing.xs),
          child: Column(children: items),
        ),
      ],
    );
  }
}
