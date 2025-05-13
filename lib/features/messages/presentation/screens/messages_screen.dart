import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart';
import '../../../authentication/presentation/bloc/auth_bloc/auth_bloc.dart';
import '../../../../shared/widgets/app_bars/custom_app_bar.dart';
import '../../../../shared/widgets/navigation/main_scaffold.dart'; // For MainScaffoldAccess

/// Placeholder screen for the Messages feature.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.unauthenticated) {
          return Scaffold(
            appBar: CustomAppBar(
              mobileTitleText: 'Messages',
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
                    const Icon(Icons.mark_email_unread_outlined, size: 80, color: Colors.grey),
                    const SizedBox(height: 20),
                    const Text(
                      'Chat With Organizers & Friends',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Log in or sign up to send and receive messages.',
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
            mobileTitleText: 'Messages',
            onMenuPressed: () {
              MainScaffoldAccess.of(context)?.openDrawer();
            },
          ),
          body: const Center(
            child: Text('Messages Screen Content (Authenticated - Future Feature)'),
          ),
        );
      },
    );
  }
} 