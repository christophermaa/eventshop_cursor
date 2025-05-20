import 'package:flutter/material.dart';

/// A widget that visually groups a list of settings under a common title.
/// It typically uses a [Card] for elevation and padding.
class SettingsGroupWidget extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const SettingsGroupWidget({
    super.key,
    required this.title,
    required this.children,
    this.margin = const EdgeInsets.symmetric(vertical: 8.0),
    this.padding = const EdgeInsets.all(16.0),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: margin,
      elevation: 2, // Subtle elevation
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), // Softer corners
      ),
      child: Padding(
        padding: padding!,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600, // Slightly bolder title
                color: theme.colorScheme.onSurfaceVariant, // Good contrast
              ),
            ),
            const SizedBox(height: 12), // Increased spacing
            ListView.separated(
              shrinkWrap: true, // Important for Column
              physics: const NeverScrollableScrollPhysics(), // List is inside a scrollable parent typically
              itemCount: children.length,
              itemBuilder: (context, index) => children[index],
              separatorBuilder: (context, index) => Divider(
                height: 1, 
                thickness: 1, 
                color: theme.dividerColor.withOpacity(0.5),
                indent: 16, // Optional: if children have leading icons
                endIndent: 16,
              ), 
            ),
          ],
        ),
      ),
    );
  }
} 