import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart';
import '../../../authentication/presentation/bloc/auth_bloc/auth_bloc.dart'; // For auth state
import '../../../../shared/widgets/app_bars/custom_app_bar.dart'; // Import CustomAppBar
import '../../../../shared/widgets/navigation/main_scaffold.dart'; // For MainScaffoldAccess

class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          return Scaffold(
            appBar: CustomAppBar(
              mobileTitleText: 'My Tickets',
              onMenuPressed: () {
                MainScaffoldAccess.of(context)?.openDrawer();
              },
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.confirmation_number_outlined, size: 80, color: Colors.grey),
                    const SizedBox(height: 20),
                    const Text(
                      'See your purchased tickets here!',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Log in or sign up to view your tickets and manage your event bookings.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.login),
                      label: const Text('Login / Sign Up'),
                      onPressed: () => context.goNamed(RouteNames.login),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),  
            ),
          );
        }
        // Authenticated view
        return Scaffold(
          appBar: CustomAppBar(
            mobileTitleText: 'My Tickets',
            onMenuPressed: () {
              MainScaffoldAccess.of(context)?.openDrawer();
            },
          ),
          body: const Center(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.airplane_ticket_outlined, size: 100, color: Colors.blueGrey),
                  SizedBox(height: 20),
                  Text('You have no tickets yet.', style: TextStyle(fontSize: 18)),
                  SizedBox(height: 10),
                  Text('Book an event to see your tickets here!', style: TextStyle(color: Colors.grey)),
                ],
            )
          ),
        );
      },
    );
  }
} 