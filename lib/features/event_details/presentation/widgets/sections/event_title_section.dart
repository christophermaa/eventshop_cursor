import 'package:flutter/material.dart';

class EventTitleSection extends StatelessWidget {
  final String? title;
  const EventTitleSection({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title ?? 'Event Title',
      style: Theme.of(context).textTheme.headlineMedium,
    );
  }
}
