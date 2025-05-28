import 'package:flutter/material.dart';

class EventBookNowButton extends StatelessWidget {
  final VoidCallback onPressed;
  const EventBookNowButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          textStyle: Theme.of(context).textTheme.labelLarge,
          // Consider using theme colors:
          // backgroundColor: Theme.of(context).colorScheme.primary,
          // foregroundColor: Theme.of(context).colorScheme.onPrimary,
        ),
        onPressed: onPressed,
        child: const Text('Book Now'),
      ),
    );
  }
}
