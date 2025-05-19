import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/reset_password_bloc/reset_password_bloc.dart';
import '../widgets/auth_form_field.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppSpacing spacing = theme.extension<AppSpacing>()!;
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set New Password'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false, // User should not go back from here
      ),
      body: BlocListener<ResetPasswordBloc, ResetPasswordState>(
        listener: (context, state) {
          if (state.status == ResetPasswordStatus.failure || state.status == ResetPasswordStatus.validationFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Could not update password.')),
              );
          } else if (state.status == ResetPasswordStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Password updated successfully! You can now log in with your new password.')),
              );
            context.goNamed(RouteNames.login);
          }
        },
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(spacing.l),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'Create a New Password',
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.s),
                  Text(
                    'Please enter your new password below. Make sure it is secure (at least 6 characters).',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.xl),
                  _NewPasswordInput(),
                  SizedBox(height: spacing.m),
                  _ConfirmPasswordInput(),
                  SizedBox(height: spacing.xl),
                  _SubmitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NewPasswordInput extends StatefulWidget {
  const _NewPasswordInput();

  @override
  State<_NewPasswordInput> createState() => _NewPasswordInputState();
}

class _NewPasswordInputState extends State<_NewPasswordInput> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
      buildWhen: (previous, current) => previous.newPassword != current.newPassword,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'New Password',
          hintText: 'Enter your new password',
          obscureText: _obscureText,
          onChanged: (password) => context.read<ResetPasswordBloc>().add(ResetPasswordNewPasswordChanged(password)),
          prefixIcon: Icons.lock_outline,
          // Suffix icon for visibility toggle requires AuthFormField to support it or use TextFormField directly
          // For now, keeping it simple. If needed, AuthFormField can be enhanced or TextFormField used.
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a password.';
            }
            if (value.length < 6) {
              return 'Password must be at least 6 characters.';
            }
            return null; // Return null if valid
          },
        );
      },
    );
  }
}

class _ConfirmPasswordInput extends StatefulWidget {
  const _ConfirmPasswordInput();

  @override
  State<_ConfirmPasswordInput> createState() => _ConfirmPasswordInputState();
}

class _ConfirmPasswordInputState extends State<_ConfirmPasswordInput> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    // Access BLoC for password match validation message if needed, or for dynamic errorText
    final bloc = context.watch<ResetPasswordBloc>();

    return AuthFormField(
      labelText: 'Confirm New Password',
      hintText: 'Re-enter your new password',
      obscureText: _obscureText,
      onChanged: (password) => context.read<ResetPasswordBloc>().add(ResetPasswordConfirmPasswordChanged(password)),
      prefixIcon: Icons.lock_outline,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please confirm your password.';
        }
        if (bloc.state.newPassword != value) {
          return 'Passwords do not match.';
        }
        return null; // Return null if valid
      },
    );
  }
}

class _SubmitButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    return BlocBuilder<ResetPasswordBloc, ResetPasswordState>(
      builder: (context, state) {
        return state.status == ResetPasswordStatus.loading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, spacing.buttonHeight),
                  // Consider using theme.elevatedButtonTheme.style for consistency
                ),
                onPressed: state.isValid
                    ? () => context.read<ResetPasswordBloc>().add(const ResetPasswordSubmitted())
                    : null, 
                child: const Text('Set New Password'),
              );
      },
    );
  }
} 