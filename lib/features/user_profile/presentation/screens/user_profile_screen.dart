import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import '../../../../core/navigation/route_names.dart';
import '../../../../shared/widgets/app_bars/custom_app_bar.dart';
import '../../../../shared/widgets/navigation/main_scaffold.dart'; // For MainScaffoldAccess

/// Placeholder screen for User Profile.
class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        mobileTitleText: 'Profile',
        onMenuPressed: () {
          MainScaffoldAccess.of(context)?.openDrawer();
        },
      ),
      body: const Center(
        child: Text('User Profile Screen Content'),
      ),
    );
  }
} 