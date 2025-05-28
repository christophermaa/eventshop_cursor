import 'package:flutter/material.dart';
// Consider importing flutter_html if HTML rendering is complex
// import 'package:flutter_html/flutter_html.dart';

class EventDescriptionSection extends StatelessWidget {
  final String? descriptionHtml;
  const EventDescriptionSection({super.key, this.descriptionHtml});

  @override
  Widget build(BuildContext context) {
    if (descriptionHtml == null || descriptionHtml!.isEmpty) {
      return const SizedBox.shrink();
    }
    // TODO: Implement proper HTML rendering if required.
    // For now, displaying as plain text.
    // Consider using flutter_html package for rich text.
    return Text(
      descriptionHtml!, // Basic text rendering
      style: Theme.of(context).textTheme.bodyMedium,
    );
  }
}
