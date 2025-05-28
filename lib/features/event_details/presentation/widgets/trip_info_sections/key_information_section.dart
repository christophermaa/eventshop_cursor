import 'package:flutter/material.dart';
import 'package:eventshop_cursor/features/event_details/data/models/trip_details_model.dart';

/// A section to display key information for a trip.
class KeyInformationSection extends StatelessWidget {
  /// The trip details model.
  final TripDetailsModel tripDetails;

  /// Creates a [KeyInformationSection].
  const KeyInformationSection({Key? key, required this.tripDetails}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sections = tripDetails.keyInformationSections;

    if (sections == null || sections.isEmpty) {
      return const SizedBox.shrink(); // Or a 'No key information' message
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Key Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...sections.map((section) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (section.title != null && section.title!.isNotEmpty)
                  Text(
                    section.title!,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                if (section.title != null && section.title!.isNotEmpty && section.contentHtml != null && section.contentHtml!.isNotEmpty)
                  const SizedBox(height: 4),
                if (section.contentHtml != null && section.contentHtml!.isNotEmpty)
                  Text(section.contentHtml!), // Consider using HtmlWidget for rich text
                if (section.iconIdentifier != null && section.iconIdentifier!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text('Icon: ${section.iconIdentifier}', style: const TextStyle(fontStyle: FontStyle.italic)),
                  ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }
}
