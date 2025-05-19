import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'dart:ui';
import '../../../../../core/theme/app_theme.dart';
import '../../bloc/onboarding_bloc/onboarding_bloc.dart';
import '../../../../../core/navigation/route_names.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';

class OnboardingPreferencesScreen extends StatefulWidget {
  const OnboardingPreferencesScreen({super.key});

  @override
  State<OnboardingPreferencesScreen> createState() => _OnboardingPreferencesScreenState();
}

class _OnboardingPreferencesScreenState extends State<OnboardingPreferencesScreen> {
  final _formKey = GlobalKey<FormState>();

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'fi', 'name': 'Suomi (Finnish)'},
  ];

  final List<Map<String, String>> _themeModes = [
    {'code': 'light', 'name': 'Light Mode'},
    {'code': 'dark', 'name': 'Dark Mode'},
    {'code': 'system', 'name': 'System Default'},
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _submitPreferences(OnboardingState blocState) {
    FocusScope.of(context).unfocus();

    if (blocState.homeCountryCode == null || blocState.homeCountryCode!.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Please select your country.')));
      return;
    }

    context.read<OnboardingBloc>().add(
          OnboardingPreferencesSubmitted(
            language: blocState.language,
            themeMode: blocState.themeMode,
            homeCity: blocState.homeCity,
            countryCode: blocState.homeCountryCode,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final inputDecorationTheme = Theme.of(context).inputDecorationTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Your Preferences'),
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
          if (state.status == OnboardingStatus.complete) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Onboarding completed! Redirecting...')));
          }
          if (state.status == OnboardingStatus.consents) { 
             print('[OnboardingPreferencesScreen] Navigating FORWARD to ${RouteNames.onboardingConsents}');
            context.goNamed(RouteNames.onboardingConsents);
          }
          if (state.status == OnboardingStatus.profileDetails) {
            print('[OnboardingPreferencesScreen] Navigating BACK to ${RouteNames.onboardingProfileDetails}');
            context.goNamed(RouteNames.onboardingProfileDetails);
          }
          if (state.status == OnboardingStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          bool isLoadingForThisStep = state.status == OnboardingStatus.loading && state.currentStep == 1;

          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(appSpacing.l),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: AbsorbPointer(
                    absorbing: isLoadingForThisStep,
                    child: Opacity(
                      opacity: isLoadingForThisStep ? 0.5 : 1.0,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Customize your experience', 
                                style: textTheme.headlineSmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                          SizedBox(height: appSpacing.xl),
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'Preferred Language'),
                            value: state.language ?? 'en',
                            items: _languages.map((lang) {
                              return DropdownMenuItem<String>(
                                value: lang['code'],
                                child: Text(lang['name']!),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              context.read<OnboardingBloc>().add(OnboardingPreferencesDataChanged(language: newValue));
                            },
                          ),
                          SizedBox(height: appSpacing.l),
                          DropdownButtonFormField<String>(
                            decoration: const InputDecoration(labelText: 'App Theme'),
                            value: state.themeMode ?? 'system',
                            items: _themeModes.map((theme) {
                              return DropdownMenuItem<String>(
                                value: theme['code'],
                                child: Text(theme['name']!),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              context.read<OnboardingBloc>().add(OnboardingPreferencesDataChanged(themeMode: newValue));
                            },
                          ),
                          SizedBox(height: appSpacing.l),
                          Row(
                            children: [
                              Text(
                                'Your Location',
                                style: inputDecorationTheme.labelStyle ?? textTheme.bodyLarge?.copyWith(color: Theme.of(context).hintColor),
                              ),
                              SizedBox(width: appSpacing.xs),
                              Tooltip(
                                message: 'This helps us suggest events and trips relevant to your area. You can change this later.',
                                child: Icon(
                                  Icons.info_outline,
                                  size: 18, 
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: appSpacing.xs), 
                          Container(
                            decoration: BoxDecoration(
                              color: inputDecorationTheme.fillColor ?? Theme.of(context).colorScheme.surfaceContainerHighest,
                              border: Border.all(color: inputDecorationTheme.enabledBorder?.borderSide.color ?? Theme.of(context).dividerColor),
                              borderRadius: (inputDecorationTheme.border is OutlineInputBorder)
                                  ? (inputDecorationTheme.border as OutlineInputBorder).borderRadius
                                  : BorderRadius.circular(appSpacing.borderRadiusLarge),
                            ),
                            child: CountryCodePicker(
                              onChanged: (CountryCode countryCode) {
                                context.read<OnboardingBloc>().add(OnboardingPreferencesDataChanged(countryCode: countryCode.code));
                              },
                              initialSelection: state.homeCountryCode ?? 'FI',
                              showCountryOnly: true,
                              showOnlyCountryWhenClosed: true,
                              alignLeft: false,
                              favorite: const ['FI', 'SE', 'NO', 'DK', 'CA'],
                              textStyle: textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                              padding: inputDecorationTheme.contentPadding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              flagWidth: 24,
                              dialogBackgroundColor: Theme.of(context).dialogTheme.backgroundColor,
                              dialogTextStyle: Theme.of(context).dialogTheme.contentTextStyle,
                              dialogSize: Size( 
                                (MediaQuery.of(context).size.width * 0.9).clamp(320.0, 500.0),
                                MediaQuery.of(context).size.height * 0.7
                              ),
                              searchDecoration: InputDecoration(
                                hintText: 'Search country',
                                hintStyle: inputDecorationTheme.hintStyle,
                                labelStyle: inputDecorationTheme.labelStyle,
                                filled: true,
                                fillColor: inputDecorationTheme.fillColor?.withOpacity(0.8) ?? Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.8),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(appSpacing.borderRadiusMedium),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(appSpacing.borderRadiusMedium),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(appSpacing.borderRadiusMedium),
                                  borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1),
                                ),
                                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              ),
                              searchStyle: textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ),
                          SizedBox(height: appSpacing.xxl),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(double.infinity, appSpacing.buttonHeight),
                            ),
                            onPressed: isLoadingForThisStep
                                ? null
                                : () => _submitPreferences(state),
                            child: isLoadingForThisStep
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Text('Continue'), 
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
} 