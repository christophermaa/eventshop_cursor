import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart';

/// A screen that displays a splash image or animation for a short period
/// before navigating to the main content of the app.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Start a timer to navigate after a specified duration.
    Timer(const Duration(seconds: 2), () {
      // Ensure the widget is still mounted before attempting to navigate.
      if (mounted) {
        // Navigate to the discovery screen, replacing the splash screen in the history.
        context.go(RouteNames.discovery);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Displays a centered loading indicator as a placeholder splash screen content.
    // This can be replaced with an image, logo, or animation.
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Loading EventShop...'),
          ],
        ),
      ),
    );
  }
} 