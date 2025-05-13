import 'package:flutter/material.dart';

/// Placeholder widget for a location selector.
/// Functionality to be implemented later.
class LocationSelectorWidget extends StatelessWidget {
  const LocationSelectorWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // TODO: Implement location selection UI and logic
    return OutlinedButton.icon(
      icon: const Icon(Icons.location_on_outlined, size: 16),
      label: const Text('Select Location'),
      onPressed: () {
        // Placeholder action
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location selection not implemented yet.')),
        );
      },
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        textStyle: Theme.of(context).textTheme.labelSmall,
      ),
    );
  }
} 