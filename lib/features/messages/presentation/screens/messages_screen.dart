import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import '../../../../core/navigation/route_names.dart';
import '../../../../shared/widgets/app_bars/custom_app_bar.dart';
import '../../../../shared/widgets/navigation/main_scaffold.dart'; // For MainScaffoldAccess

/// Placeholder screen for the Messages feature.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        mobileTitleText: 'Messages',
        onMenuPressed: () {
          MainScaffoldAccess.of(context)?.openDrawer();
        },
      ),
      body: const Center(
        child: Text('Messages Screen Content (Future Feature)'),
      ),
    );
  }
} 