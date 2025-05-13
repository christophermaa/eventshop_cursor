import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_theme.dart'; // Corrected path
import '../../bloc/onboarding_bloc/onboarding_bloc.dart';

/// First step of the onboarding process: Collecting profile details.
class OnboardingProfileDetailsScreen extends StatefulWidget {
  const OnboardingProfileDetailsScreen({super.key});

  @override
  State<OnboardingProfileDetailsScreen> createState() => _OnboardingProfileDetailsScreenState();
}

class _OnboardingProfileDetailsScreenState extends State<OnboardingProfileDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _submitProfileDetails() {
    if (_formKey.currentState!.validate()) {
      context.read<OnboardingBloc>().add(
            OnboardingProfileDetailsSubmitted(
              firstName: _firstNameController.text.trim(),
              lastName: _lastNameController.text.trim(),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false, // No back button for onboarding steps
      ),
      body: BlocListener<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state is OnboardingFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.message)),
              );
          }
          // Navigation to the next step will be handled by the router based on OnboardingBloc state changes
          // or by AuthBloc state if OnboardingSuccess leads to AuthProfileUpdated.
        },
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(appSpacing.l), // Was medium (16.0)
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400), // Max width for content
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Tell us a bit about yourself',
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: appSpacing.xl), // Was large (24.0)
                    TextFormField(
                      controller: _firstNameController,
                      decoration: const InputDecoration(labelText: 'First Name'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your first name';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.name,
                    ),
                    SizedBox(height: appSpacing.l), // Was medium (16.0)
                    TextFormField(
                      controller: _lastNameController,
                      decoration: const InputDecoration(labelText: 'Last Name'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your last name';
                        }
                        return null;
                      },
                      textInputAction: TextInputAction.done,
                      keyboardType: TextInputType.name,
                      onFieldSubmitted: (_) => _submitProfileDetails(),
                    ),
                    SizedBox(height: appSpacing.xxl), // Was extraLarge (32.0)
                    BlocBuilder<OnboardingBloc, OnboardingState>(
                      builder: (context, state) {
                        if (state is OnboardingStepLoading && state.loadingStep == 0) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        return ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: Size(double.infinity, appSpacing.buttonHeight),
                          ),
                          onPressed: _submitProfileDetails,
                          child: const Text('Continue'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
} 