import 'package:flutter/material.dart';

/// Represents a destination item in the main navigation (BottomNavBar/NavigationRail).
class NavigationDestinationModel {
  /// The label text for the destination.
  final String label;

  /// The icon for the destination.
  final IconData icon;

  /// The icon for the destination when it is selected (optional).
  /// If null, the [icon] will be used for both selected and unselected states.
  final IconData? selectedIcon;

  /// The route path this destination navigates to.
  final String routePath;

  const NavigationDestinationModel({
    required this.label,
    required this.icon,
    this.selectedIcon,
    required this.routePath,
  });
} 