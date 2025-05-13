import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart'; // For context.goNamed
import 'package:url_launcher/url_launcher.dart'; // For opening links
import '../../../../../core/navigation/route_names.dart'; // Corrected path
import '../../../../../core/theme/app_theme.dart';
import '../../bloc/onboarding_bloc/onboarding_bloc.dart';
import '../../../../../shared/widgets/buttons/auth_gradient_button.dart'; // Corrected import

class OnboardingConsentsScreen extends StatefulWidget {
  const OnboardingConsentsScreen({super.key});

  @override
  State<OnboardingConsentsScreen> createState() => _OnboardingConsentsScreenState();
}

class _OnboardingConsentsScreenState extends State<OnboardingConsentsScreen> {
  bool _termsAccepted = false;
  bool _privacyPolicyAccepted = false;
  bool _marketingConsent = false; // Default to false

  void _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not launch $urlString')),
        );
      }
    }
  }

  void _submitConsents(OnboardingState currentState) { // Pass current state to check loading status
    if (currentState.status == OnboardingStatus.loading) return; // Prevent multiple submissions

    if (!_termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the Terms of Service to continue.')),
      );
      return;
    }
    if (!_privacyPolicyAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must accept the Privacy Policy to continue.')),
      );
      return;
    }

    context.read<OnboardingBloc>().add(
          OnboardingConsentsSubmitted(
            termsAccepted: _termsAccepted,
            privacyPolicyAccepted: _privacyPolicyAccepted,
            marketingConsent: _marketingConsent,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Legal & Consents'),
        automaticallyImplyLeading: false,
      ),
      body: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state.status == OnboardingStatus.preferences) {
            context.goNamed(RouteNames.onboardingPreferences);
          }
          if (state.status == OnboardingStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(appSpacing.l),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text(
                      'Please review and accept the following:',
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: appSpacing.xl),
                    CheckboxListTile(
                      title: RichText(
                        text: TextSpan(
                          style: textTheme.bodyLarge,
                          children: [
                            const TextSpan(text: 'I agree to the '),
                            TextSpan(
                              text: 'Terms of Service',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()..onTap = () => _launchURL('https://example.com/terms'), // Replace with actual URL
                            ),
                          ],
                        ),
                      ),
                      value: _termsAccepted,
                      onChanged: (bool? value) {
                        setState(() {
                          _termsAccepted = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: appSpacing.m),
                    CheckboxListTile(
                      title: RichText(
                        text: TextSpan(
                          style: textTheme.bodyLarge,
                          children: [
                            const TextSpan(text: 'I have read and agree to the '),
                            TextSpan(
                              text: 'Privacy Policy',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()..onTap = () => _launchURL('https://example.com/privacy'), // Replace with actual URL
                            ),
                          ],
                        ),
                      ),
                      value: _privacyPolicyAccepted,
                      onChanged: (bool? value) {
                        setState(() {
                          _privacyPolicyAccepted = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: appSpacing.m),
                    CheckboxListTile(
                      title: Text(
                        'I agree to receive marketing emails and updates (optional)',
                        style: textTheme.bodyLarge,
                      ),
                      value: _marketingConsent,
                      onChanged: (bool? value) {
                        setState(() {
                          _marketingConsent = value ?? false;
                        });
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: appSpacing.xxl),
                    AuthGradientButton(
                        text: 'Continue',
                        isLoading: state.status == OnboardingStatus.loading && state.currentStep == 1,
                        onPressed: () => _submitConsents(state), // Pass current state
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
} 