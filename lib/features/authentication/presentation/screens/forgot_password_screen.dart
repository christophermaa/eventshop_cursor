import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/forgot_password_bloc/forgot_password_bloc.dart';
import '../widgets/auth_form_field.dart'; // Reusing AuthFormField

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppSpacing spacing = theme.extension<AppSpacing>()!;
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        listener: (context, state) {
          if (state.status == ForgotPasswordStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Password Reset Failed')),
              );
          } else if (state.status == ForgotPasswordStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('If an account exists for this email, a password reset link has been sent. Please check your inbox.')),
              );
            // Optionally navigate back or to login screen
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(RouteNames.login);
            }
          } else if (state.status == ForgotPasswordStatus.validationFailure) {
             ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Please enter a valid email.')),
              );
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
                    'Reset Your Password',
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.s),
                  Text(
                    'Enter your email address and we\'ll send you a link to reset your password.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.xl),
                  _EmailInput(),
                  SizedBox(height: spacing.l),
                  _SubmitButton(),
                  SizedBox(height: spacing.m),
                  TextButton(
                    onPressed: () => context.goNamed(RouteNames.login),
                    child: const Text('Back to Login'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmailInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
      buildWhen: (previous, current) => previous.email != current.email || previous.status != current.status,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'Email Address',
          hintText: 'Enter your email',
          keyboardType: TextInputType.emailAddress,
          onChanged: (email) => context.read<ForgotPasswordBloc>().add(ForgotPasswordEmailChanged(email)),
          prefixIcon: Icons.email_outlined,
        );
      },
    );
  }
}

class _SubmitButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    return BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
      builder: (context, state) {
        return state.status == ForgotPasswordStatus.loading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, spacing.buttonHeight),
                ),
                onPressed: state.isValid
                    ? () => context.read<ForgotPasswordBloc>().add(const ForgotPasswordSubmitted())
                    : null,
                child: const Text('Send Reset Link'),
              );
      },
    );
  }
} 