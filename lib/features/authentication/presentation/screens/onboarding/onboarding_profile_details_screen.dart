import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../../core/navigation/route_names.dart';
import '../../../../../core/theme/app_theme.dart';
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
  late PhoneController _phoneController;
  DateTime? _selectedDateOfBirth;

  @override
  void initState() {
    super.initState();
    final currentState = context.read<OnboardingBloc>().state;
    _firstNameController.text = currentState.firstName;
    _lastNameController.text = currentState.lastName;
    PhoneNumber? initialPhoneNumber;
    if (currentState.phoneNumber != null && currentState.phoneNumber!.isNotEmpty) {
      try {
        initialPhoneNumber = PhoneNumber.parse(currentState.phoneNumber!);
      } catch (e) {
        print('Error parsing initial phone number from BLoC state: ${currentState.phoneNumber}, error: $e');
        initialPhoneNumber = const PhoneNumber(isoCode: IsoCode.FI, nsn: '');
      }
    } else {
      initialPhoneNumber = const PhoneNumber(isoCode: IsoCode.FI, nsn: '');
    }
    _phoneController = PhoneController(initialValue: initialPhoneNumber);
    _selectedDateOfBirth = currentState.dateOfBirth;

    _firstNameController.addListener(() {
      context.read<OnboardingBloc>().add(OnboardingProfileDataChanged(firstName: _firstNameController.text));
    });
    _lastNameController.addListener(() {
      context.read<OnboardingBloc>().add(OnboardingProfileDataChanged(lastName: _lastNameController.text));
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submitProfileDetails() {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      final blocState = context.read<OnboardingBloc>().state;
      final phoneNumberValue = _phoneController.value;
      final l10n = AppLocalizations.of(context)!;

      final String currentPhoneNumberForSubmit = phoneNumberValue?.international ?? blocState.phoneNumber ?? '';
      
      if (currentPhoneNumberForSubmit.isEmpty) {
         ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.onboardingProfileDetailsInvalidPhoneSnackbar)),
          );
        return;
      }
      
      if (blocState.dateOfBirth == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.onboardingProfileDetailsMissingDobSnackbar)),
          );
        return;
      }

      context.read<OnboardingBloc>().add(
            OnboardingProfileDetailsSubmitted(
              firstName: blocState.firstName,
              lastName: blocState.lastName,
              phoneNumber: currentPhoneNumberForSubmit,
              dateOfBirth: blocState.dateOfBirth,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appSpacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.onboardingProfileDetailsTitle),
      ),
      body: BlocConsumer<OnboardingBloc, OnboardingState>(
        listener: (context, state) {
          print('[OnboardingProfileDetailsScreen] BlocListener received state: ${state.status}, step: ${state.currentStep}');
          if (state.status == OnboardingStatus.error && state.errorMessage != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
          } else if (state.status == OnboardingStatus.preferences) {
            print('[OnboardingProfileDetailsScreen] Navigating to ${RouteNames.onboardingPreferences}');
            context.goNamed(RouteNames.onboardingPreferences);
          }
        },
        builder: (context, state) {
          bool isLoadingForThisStep = state.status == OnboardingStatus.loading && state.currentStep == 0;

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
                          Text(
                            l10n.onboardingProfileDetailsHeader,
                            style: textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: appSpacing.xl),
                          TextFormField(
                            controller: _firstNameController,
                            decoration: InputDecoration(labelText: l10n.onboardingProfileDetailsFirstNameLabel),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.onboardingProfileDetailsFirstNameValidator;
                              }
                              return null;
                            },
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.name,
                          ),
                          SizedBox(height: appSpacing.l),
                          TextFormField(
                            controller: _lastNameController,
                            decoration: InputDecoration(labelText: l10n.onboardingProfileDetailsLastNameLabel),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.onboardingProfileDetailsLastNameValidator;
                              }
                              return null;
                            },
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.name,
                          ),
                          SizedBox(height: appSpacing.l),
                          PhoneFormField(
                            controller: _phoneController,
                            decoration: InputDecoration(
                              labelText: l10n.onboardingProfileDetailsPhoneNumberLabel,
                              hintText: l10n.onboardingProfileDetailsPhoneNumberHint,
                              border: const OutlineInputBorder(),
                            ),
                            validator: PhoneValidator.compose([
                              PhoneValidator.required(context, errorText: l10n.editProfileValidatorPhoneNumberRequired),
                              PhoneValidator.validMobile(context, errorText: l10n.editProfileValidatorPhoneNumberInvalid),
                            ]),
                            countrySelectorNavigator: const CountrySelectorNavigator.dialog(
                                width: 500,
                                searchAutofocus: true,
                            ),
                            onChanged: (phoneNumber) {
                              if (phoneNumber != null) {
                                context.read<OnboardingBloc>().add(OnboardingProfileDataChanged(phoneNumber: phoneNumber.international));
                              } else {
                                context.read<OnboardingBloc>().add(const OnboardingProfileDataChanged(phoneNumber: ''));
                              }
                            },
                            enabled: true,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            isCountrySelectionEnabled: true,
                            isCountryButtonPersistent: true,
                            countryButtonStyle: const CountryButtonStyle(
                              showDialCode: true, 
                              showFlag: true,
                              flagSize: 16,
                            ),
                            autofillHints: const [AutofillHints.telephoneNumber],
                          ),
                          SizedBox(height: appSpacing.l),
                          Row(
                            children: [
                              Text(
                                l10n.onboardingProfileDetailsDateOfBirthLabel,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: Theme.of(context).inputDecorationTheme.labelStyle?.color ?? Theme.of(context).hintColor,
                                  fontSize: textTheme.bodyLarge?.fontSize
                                ),
                              ),
                              Tooltip(
                                message: l10n.onboardingProfileDetailsDateOfBirthTooltip,
                                child: Icon(
                                  Icons.info_outline,
                                  size: 18,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: appSpacing.xs),
                          InkWell(
                            onTap: isLoadingForThisStep ? null : () async {
                              final DateTime? picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedDateOfBirth ?? context.read<OnboardingBloc>().state.dateOfBirth ?? DateTime(DateTime.now().year - 18, DateTime.now().month, DateTime.now().day),
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                                helpText: l10n.onboardingProfileDetailsSelectDateHint,
                                errorFormatText: 'Enter a valid date',
                                errorInvalidText: 'Enter a date within the allowed range',
                                fieldLabelText: l10n.onboardingProfileDetailsDateOfBirthLabel,
                                fieldHintText: l10n.onboardingProfileDetailsSelectDateHint,
                              );
                              if (picked != null) {
                                setState(() {
                                  _selectedDateOfBirth = picked;
                                });
                                context.read<OnboardingBloc>().add(OnboardingProfileDataChanged(dateOfBirth: picked));
                              }
                            },
                            child: InputDecorator(
                              decoration: InputDecoration(
                                hintText: l10n.onboardingProfileDetailsSelectDateHint,
                                suffixIcon: Icon(Icons.calendar_today, color: colorScheme.primary),
                              ),
                              child: Text(
                                _selectedDateOfBirth == null
                                    ? l10n.onboardingProfileDetailsSelectDateHint
                                    : DateFormat.yMMMd().format(_selectedDateOfBirth!),
                                style: _selectedDateOfBirth == null
                                    ? textTheme.bodyLarge?.copyWith(color: Theme.of(context).hintColor)
                                    : textTheme.bodyLarge,
                              ),
                            ),
                          ),
                          SizedBox(height: appSpacing.xxl),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: Size(double.infinity, appSpacing.buttonHeight),
                            ),
                            onPressed: isLoadingForThisStep ? null : _submitProfileDetails,
                            child: isLoadingForThisStep
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : Text(l10n.onboardingContinueButton),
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