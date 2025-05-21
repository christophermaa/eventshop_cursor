/// Placeholder for EditProfileScreen
// import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:eventshop_cursor/features/authentication/presentation/bloc/auth_bloc/auth_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_state.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/profile_avatar_widget.dart';
import 'package:eventshop_cursor/shared/widgets/app_bars/custom_app_bar.dart';
import 'package:eventshop_cursor/shared/widgets/buttons/primary_button.dart';
import 'package:eventshop_cursor/shared/widgets/fields/custom_text_form_field.dart'; // Assuming this exists
import 'package:eventshop_cursor/core/config/app_constants.dart';
import 'package:phone_form_field/phone_form_field.dart'; // Added for phone field
import 'package:eventshop_cursor/shared/localization/l10n/app_localizations.dart';

/// Screen for editing user profile information.
///
/// Allows users to update their display name, bio, and avatar.
/// Interacts with [ProfileBloc] to load current profile data and submit updates.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _bioController;
  late PhoneController _phoneController; // Added

  String? _currentUserId;
  ProfileModel? _currentProfile;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController();
    _lastNameController = TextEditingController();
    _bioController = TextEditingController();
    
    final profileState = context.read<ProfileBloc>().state;
    PhoneNumber? initialPhoneNumber;
    if (profileState is ProfileLoaded) {
      _currentProfile = profileState.profile;
      _currentUserId = _currentProfile?.id;
      _firstNameController.text = _currentProfile?.firstName ?? '';
      _lastNameController.text = _currentProfile?.lastName ?? '';
      _bioController.text = _currentProfile?.bio ?? '';
      if (_currentProfile?.phoneNumber != null && _currentProfile!.phoneNumber!.isNotEmpty) {
        try {
          initialPhoneNumber = PhoneNumber.parse(_currentProfile!.phoneNumber!);
        } catch (e) {
          // Use a logger in a real app
          print('Error parsing initial phone number from profile: ${_currentProfile!.phoneNumber}, error: $e');
          initialPhoneNumber = const PhoneNumber(isoCode: IsoCode.FI, nsn: ''); // Default to Finland
        }
      } else {
        initialPhoneNumber = const PhoneNumber(isoCode: IsoCode.FI, nsn: '');
      }
    } else {
       initialPhoneNumber = const PhoneNumber(isoCode: IsoCode.FI, nsn: ''); // Default if profile not loaded
      final authState = context.read<AuthBloc>().state;
      if (authState.status == AuthStatus.authenticated && authState.user.id.isNotEmpty) {
        _currentUserId = authState.user.id;
        // If profile not loaded, and we have a user ID, load it.
        if (profileState is! ProfileLoaded && profileState is! ProfileLoading) {
           context.read<ProfileBloc>().add(LoadProfile(_currentUserId!));
        }
      }
    }
    _phoneController = PhoneController(initialValue: initialPhoneNumber); // Initialize PhoneController
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _bioController.dispose();
    _phoneController.dispose(); // Added
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_currentUserId == null) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
              content: Text(AppLocalizations.of(context).editProfileErrorUserNotIdentified),
              backgroundColor: Colors.red,
            ));
        return;
      }

      final updatedProfile = ProfileModel(
        id: _currentUserId!,
        // Keep existing non-editable fields from _currentProfile or fetch if needed
        email: _currentProfile?.email, // Email is typically not editable here
        avatarUrl: _currentProfile?.avatarUrl, // Avatar is handled by ProfileAvatarWidget
        username: _currentProfile?.username, // Assuming username is not editable or set elsewhere
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        onboardingCompleted: _currentProfile?.onboardingCompleted ?? false,
        termsAcceptedAt: _currentProfile?.termsAcceptedAt,
        privacyPolicyAcceptedAt: _currentProfile?.privacyPolicyAcceptedAt,
        // Update editable fields
        displayName: _currentProfile?.displayName,
        bio: _bioController.text.trim(),
        phoneNumber: _phoneController.value.international, // Added
      );
      context.read<ProfileBloc>().add(UpdateProfileInfo(updatedProfile));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AppSpacing spacing = theme.extension<AppSpacing>()!;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(mobileTitleText: l10n.editProfileScreenTitle, showBackButton: true),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text(l10n.profileUpdatedSuccessfully),
                backgroundColor: Colors.green,
              ));
            // Optionally pop or navigate back
            if (context.canPop()) {
              context.pop();
            }
          } else if (state is ProfileError) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text('${l10n.profileUpdateFailedPrefix}${state.message}'),
                backgroundColor: theme.colorScheme.error,
              ));
          } else if (state is ProfileLoaded) {
            // If profile is loaded/reloaded, update text fields
             if (_currentProfile?.id != state.profile.id || _currentProfile != state.profile) {
                setState(() {
                  _currentProfile = state.profile;
                  _currentUserId = _currentProfile?.id;
                  _firstNameController.text = _currentProfile?.firstName ?? '';
                  _lastNameController.text = _currentProfile?.lastName ?? '';
                  _bioController.text = _currentProfile?.bio ?? '';
                  if (_currentProfile?.phoneNumber != null && _currentProfile!.phoneNumber!.isNotEmpty) {
                    try {
                       _phoneController.value = PhoneNumber.parse(_currentProfile!.phoneNumber!);
                    } catch (e) { /* Already handled in initState, or log */ }
                  } else {
                     _phoneController.value = const PhoneNumber(isoCode: IsoCode.FI, nsn: '');
                  }
                });
            }
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading && _currentProfile == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (_currentUserId == null && state is! ProfileLoading) {
             return Center(
              child: Padding(
                padding: EdgeInsets.all(spacing.edge),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.editProfileErrorCouldNotIdentifyUser),
                    SizedBox(height: spacing.m),
                    PrimaryButton(
                      text: l10n.goBackButton,
                      onPressed: () {
                        if (context.canPop()) context.pop();
                      },
                    )
                  ],
                ),
              ),
            );
          }

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
              child: SingleChildScrollView(
                padding: EdgeInsets.all(spacing.edge),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Center(
                        child: ProfileAvatarWidget(
                          userId: _currentUserId!, // Assumes _currentUserId is non-null here
                          editable: true,
                        ),
                      ),
                      SizedBox(height: spacing.xxl),
                      //Text(l10n.firstName, style: theme.textTheme.titleMedium),
                      SizedBox(height: spacing.s),
                      CustomTextFormField(
                        controller: _firstNameController,
                        labelText: l10n.firstName,
                        hintText: l10n.editProfileHintFirstName,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.editProfileValidatorFirstNameEmpty;
                          }
                          if (value.length > 50) {
                            return l10n.editProfileValidatorFirstNameTooLong;
                          }
                          return null;
                        },
                        textInputAction: TextInputAction.next,
                      ),
                      SizedBox(height: spacing.l),
                      //Text(l10n.lastName, style: theme.textTheme.titleMedium),
                      SizedBox(height: spacing.s),
                      CustomTextFormField(
                        controller: _lastNameController,
                        labelText: l10n.lastName,
                        hintText: l10n.editProfileHintLastName,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return l10n.editProfileValidatorLastNameEmpty;
                          }
                          if (value.length > 50) {
                            return l10n.editProfileValidatorLastNameTooLong;
                          }
                          return null;
                        },
                        textInputAction: TextInputAction.next,
                      ),
                      SizedBox(height: spacing.l),
                      //Text(l10n.editProfileLabelPhoneNumber, style: theme.textTheme.titleMedium),
                      SizedBox(height: spacing.s),
                      PhoneFormField(
                        controller: _phoneController,
                        decoration: InputDecoration(
                          labelText: l10n.editProfileLabelPhoneNumber,
                          hintText: l10n.editProfileHintPhoneNumber,
                          border: const OutlineInputBorder(), // Consistent styling
                          focusedBorder: OutlineInputBorder( // Added for consistency
                            borderSide: BorderSide(color: theme.primaryColor, width: 2.0),
                          ),
                          enabledBorder: OutlineInputBorder( // Added for consistency
                            borderSide: BorderSide(color: theme.colorScheme.outline.withOpacity(0.7)),
                          ),
                          errorBorder: OutlineInputBorder( // Added for consistency
                            borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
                          ),
                          focusedErrorBorder: OutlineInputBorder( // Added for consistency
                            borderSide: BorderSide(color: theme.colorScheme.error, width: 2.0),
                          ),
                        ),
                        validator: (PhoneNumber? p) { // Now uses the validator from the package
                          if (p == null || p.nsn.isEmpty) {
                            return l10n.editProfileValidatorPhoneNumberRequired;
                          }
                          if (!p.isValid(type: PhoneNumberType.mobile)){
                             return l10n.editProfileValidatorPhoneNumberInvalid;
                          }
                          return null;
                        },
                        countrySelectorNavigator: const CountrySelectorNavigator.dialog(
                            width: 500,
                            searchAutofocus: true,
                            // The package handles localization for its internal search hint
                        ),
                        onChanged: (phoneNumber) {
                            // Value is stored in _phoneController.value, no need to dispatch BLoC event here for ProfileBloc
                            // Unlike onboarding, we submit the whole form at once.
                        },
                        enabled: true,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        isCountrySelectionEnabled: true,
                        isCountryButtonPersistent: true, // Shows country button next to field
                        countryButtonStyle: const CountryButtonStyle(
                          showDialCode: true, 
                          showFlag: true,
                          flagSize: 16,
                        ),
                        autofillHints: const [AutofillHints.telephoneNumber],
                      ),
                      SizedBox(height: spacing.l),
                      //Text(l10n.editProfileLabelBio, style: theme.textTheme.titleMedium),
                      SizedBox(height: spacing.s),
                      CustomTextFormField(
                        controller: _bioController,
                        labelText: l10n.editProfileLabelBio,
                        hintText: l10n.editProfileHintBio,
                        maxLines: 3,
                        validator: (value) {
                          if (value != null && value.length > 250) {
                            return l10n.editProfileValidatorBioTooLong;
                          }
                          return null;
                        },
                        textInputAction: TextInputAction.done,
                         onFieldSubmitted: (_) => _submitForm(),
                      ),
                      SizedBox(height: spacing.xxl),
                      PrimaryButton(
                        text: state is ProfileUpdateInProgress ? l10n.editProfileButtonSaving : l10n.editProfileButtonSaveChanges,
                        onPressed: state is ProfileUpdateInProgress ? null : _submitForm,
                        stretch: true,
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