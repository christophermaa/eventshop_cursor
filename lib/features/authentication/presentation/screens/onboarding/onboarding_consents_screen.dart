import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart'; // For context.goNamed
import 'package:url_launcher/url_launcher.dart'; // For opening links
import 'package:eventshop_cursor/shared/localization/l10n/app_localizations.dart';
import '../../../../../core/navigation/route_names.dart'; // Corrected path
import '../../../../../core/theme/app_theme.dart';
import '../../bloc/onboarding_bloc/onboarding_bloc.dart';
// import '../../../../../shared/widgets/buttons/auth_gradient_button.dart'; // Removed AuthGradientButton

class OnboardingConsentsScreen extends StatefulWidget {
  const OnboardingConsentsScreen({super.key});

  @override
  State<OnboardingConsentsScreen> createState() => _OnboardingConsentsScreenState();
}

class _OnboardingConsentsScreenState extends State<OnboardingConsentsScreen> {
  void _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    final l10n = AppLocalizations.of(context);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.onboardingConsentsCouldNotLaunchUrlSnackbar(urlString))),
        );
      }
    }
  }

  void _submitConsents(OnboardingState blocState) { // Pass BLoC state
    final l10n = AppLocalizations.of(context);
    if (!blocState.termsAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.onboardingConsentsTermsRequiredSnackbar)),
      );
      return;
    }
    if (!blocState.privacyPolicyAccepted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.onboardingConsentsPrivacyPolicyRequiredSnackbar)),
      );
      return;
    }

    context.read<OnboardingBloc>().add(
          OnboardingConsentsSubmitted(
            termsAccepted: blocState.termsAccepted,
            privacyPolicyAccepted: blocState.privacyPolicyAccepted,
            marketingConsent: blocState.marketingConsent,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onboardingConsentsTitle),
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.read<OnboardingBloc>().add(const OnboardingPreviousStepRequested());
          },
        ),
      ),
      body: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state.status == OnboardingStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          } else if (state.status == OnboardingStatus.complete) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.onboardingConsentsCompleteWelcomeSnackbar)));
            // Navigation to main app is handled by AuthBloc stream via GoRouter
          } else if (state.status == OnboardingStatus.preferences) {
            // This is for BACKWARD navigation from Consents to Preferences
            print('[OnboardingConsentsScreen] Navigating BACK to ${RouteNames.onboardingPreferences}');
            context.goNamed(RouteNames.onboardingPreferences);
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
                      l10n.onboardingConsentsHeader,
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: appSpacing.xl),
                    CheckboxListTile(
                      title: RichText(
                        text: TextSpan(
                          style: textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          children: [
                            TextSpan(text: l10n.onboardingConsentsAgreeTo),
                            TextSpan(
                              text: l10n.onboardingConsentsTermsOfServiceLink,
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()..onTap = () => _launchURL('https://example.com/terms'),
                            ),
                          ],
                        ),
                      ),
                      value: state.termsAccepted,
                      onChanged: (bool? value) {
                        context.read<OnboardingBloc>().add(OnboardingConsentsDataChanged(termsAccepted: value ?? false));
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: appSpacing.m),
                    CheckboxListTile(
                      title: RichText(
                        text: TextSpan(
                          style: textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                          children: [
                            TextSpan(text: l10n.onboardingConsentsReadAndAgreeTo),
                            TextSpan(
                              text: l10n.onboardingConsentsPrivacyPolicyLink,
                              style: TextStyle(color: Theme.of(context).colorScheme.primary, decoration: TextDecoration.underline),
                              recognizer: TapGestureRecognizer()..onTap = () => _launchURL('https://example.com/privacy'),
                            ),
                          ],
                        ),
                      ),
                      value: state.privacyPolicyAccepted,
                      onChanged: (bool? value) {
                        context.read<OnboardingBloc>().add(OnboardingConsentsDataChanged(privacyPolicyAccepted: value ?? false));
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: appSpacing.m),
                    CheckboxListTile(
                      title: Text(
                        l10n.onboardingConsentsMarketingCheckboxText,
                        style: textTheme.bodyLarge,
                      ),
                      value: state.marketingConsent,
                      onChanged: (bool? value) {
                        context.read<OnboardingBloc>().add(OnboardingConsentsDataChanged(marketingConsent: value ?? false));
                      },
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Theme.of(context).colorScheme.primary,
                    ),
                    SizedBox(height: appSpacing.xxl),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, appSpacing.buttonHeight),
                      ),
                      onPressed: (state.status == OnboardingStatus.loading && state.currentStep == 2)
                          ? null
                          : () => _submitConsents(state),
                      child: (state.status == OnboardingStatus.loading && state.currentStep == 2)
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(l10n.onboardingConsentsFinishButton),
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