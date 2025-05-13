import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_theme.dart';
import '../../bloc/onboarding_bloc/onboarding_bloc.dart';
import '../../../../../shared/widgets/buttons/auth_gradient_button.dart';

class OnboardingPreferencesScreen extends StatefulWidget {
  const OnboardingPreferencesScreen({super.key});

  @override
  State<OnboardingPreferencesScreen> createState() => _OnboardingPreferencesScreenState();
}

class _OnboardingPreferencesScreenState extends State<OnboardingPreferencesScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedLanguage = 'en'; // Default language
  String? _selectedThemeMode = 'system'; // Default theme mode
  final _homeCityController = TextEditingController();

  // Example data for dropdowns - in a real app, these might come from a config or be more dynamic
  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'fi', 'name': 'Suomi (Finnish)'},
    // Add other supported languages
  ];

  final List<Map<String, String>> _themeModes = [
    {'code': 'light', 'name': 'Light Mode'},
    {'code': 'dark', 'name': 'Dark Mode'},
    {'code': 'system', 'name': 'System Default'},
  ];

  @override
  void dispose() {
    _homeCityController.dispose();
    super.dispose();
  }

  void _submitPreferences(OnboardingState currentState) {
    if (currentState.status == OnboardingStatus.loading) return;

    if (_formKey.currentState!.validate()) {
      context.read<OnboardingBloc>().add(
            OnboardingPreferencesSubmitted(
              language: _selectedLanguage,
              themeMode: _selectedThemeMode,
              homeCity: _homeCityController.text.trim().isNotEmpty ? _homeCityController.text.trim() : null,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set Your Preferences'),
        automaticallyImplyLeading: false,
      ),
      body: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          if (state.status == OnboardingStatus.complete) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Onboarding completed! Redirecting...')));
          }
          if (state.status == OnboardingStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.status == OnboardingStatus.loading && state.currentStep == 2) {
            return const Center(child: CircularProgressIndicator());
          }
          return Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(appSpacing.l),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Customize your experience (optional)',
                        style: textTheme.headlineSmall,
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: appSpacing.xl),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'Preferred Language'),
                        value: _selectedLanguage,
                        items: _languages.map((lang) {
                          return DropdownMenuItem<String>(
                            value: lang['code'],
                            child: Text(lang['name']!),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedLanguage = newValue;
                          });
                        },
                      ),
                      SizedBox(height: appSpacing.l),
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(labelText: 'App Theme'),
                        value: _selectedThemeMode,
                        items: _themeModes.map((theme) {
                          return DropdownMenuItem<String>(
                            value: theme['code'],
                            child: Text(theme['name']!),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedThemeMode = newValue;
                          });
                        },
                      ),
                      SizedBox(height: appSpacing.l),
                      TextFormField(
                        controller: _homeCityController,
                        decoration: const InputDecoration(labelText: 'Home City (Optional)'),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submitPreferences(state),
                      ),
                      SizedBox(height: appSpacing.xxl),
                      AuthGradientButton(
                        text: 'Finish Onboarding',
                        isLoading: state.status == OnboardingStatus.loading && state.currentStep == 2,
                        onPressed: () => _submitPreferences(state),
                      ),
                    ],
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