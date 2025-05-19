import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart';
import '../../../../core/theme/app_theme.dart'; 
import '../bloc/signup_bloc/signup_bloc.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/social_auth_button.dart'; // For consistency, though not used for signup directly

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(RouteNames.discovery),
        ),
        title: const Text('Create Account'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: BlocListener<SignupBloc, SignupState>(
        listener: (context, state) {
          if (state.status == SignupStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Signup Failed')),
              );
          } else if (state.status == SignupStatus.success) {
            // Navigate to OTP verification screen
            // Pass the email to OTP screen if needed for verifying OTP for that specific email
            context.pushNamed(RouteNames.otpVerification, extra: state.email);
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
                    'Join EventShop',
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.s),
                  Text(
                    'Start discovering amazing events and trips.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.xl),
                  _FullNameInput(),
                  SizedBox(height: spacing.m),
                  _EmailInput(),
                  SizedBox(height: spacing.m),
                  _PasswordInput(),
                  SizedBox(height: spacing.m),
                  _ConfirmPasswordInput(),
                  SizedBox(height: spacing.xl),
                  _SignupButton(),
                  SizedBox(height: spacing.l),
                  Row(
                    children: <Widget>[
                      const Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: spacing.s),
                        child: Text('OR', style: textTheme.bodySmall),
                      ),
                      const Expanded(child: Divider()),
                    ],
                  ),
                  SizedBox(height: spacing.l),
                  // SocialAuthButton for Google can also be offered on Signup page
                  // For simplicity, focusing on email/password first for signup form
                  // _GoogleSignupButton(), // Placeholder if you want this
                  Center(
                    child: SocialAuthButton(
                      type: SocialAuthType.google,
                      text: 'Sign up with Google',
                      onPressed: () {
                        // TODO: Implement Google Sign UP (similar to LoginBloc's Google Sign IN)
                        // This would ideally be a different event in SignupBloc if it needs
                        // to handle profile creation differently than standard Supabase Google Sign In.
                        // For now, it might just redirect to login which then handles Google sign in/up.
                        ScaffoldMessenger.of(context).showSnackBar(
                           const SnackBar(content: Text('Google Sign-up: Not yet implemented via this button. Use login page.')),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: spacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Already have an account?", style: textTheme.bodyMedium),
                      TextButton(
                        onPressed: () {
                          if (GoRouter.of(context).canPop()) {
                            context.pop();
                          } else {
                            context.pushReplacementNamed(RouteNames.login);
                          }
                        },
                        child: const Text('Log In'),
                      ),
                    ],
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

class _FullNameInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.fullName != c.fullName || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'Full Name',
          hintText: 'Enter your full name',
          prefixIcon: Icons.person_outline,
          keyboardType: TextInputType.name,
          onChanged: (name) => context.read<SignupBloc>().add(SignupFullNameChanged(name)),
          textInputAction: TextInputAction.next,
        );
      },
    );
  }
}

class _EmailInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.email != c.email || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'Email',
          hintText: 'you@example.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          onChanged: (email) => context.read<SignupBloc>().add(SignupEmailChanged(email)),
          textInputAction: TextInputAction.next,
        );
      },
    );
  }
}

class _PasswordInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.password != c.password || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'Password',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
          onChanged: (password) => context.read<SignupBloc>().add(SignupPasswordChanged(password)),
          textInputAction: TextInputAction.next,
        );
      },
    );
  }
}

class _ConfirmPasswordInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.confirmPassword != c.confirmPassword || p.status != c.status || p.password != c.password,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'Confirm Password',
          prefixIcon: Icons.lock_outline,
          obscureText: true,
          onChanged: (confirmPassword) => 
              context.read<SignupBloc>().add(SignupConfirmPasswordChanged(confirmPassword)),
          textInputAction: TextInputAction.done,
          onEditingComplete: () => context.read<SignupBloc>().add(const SignupSubmitted()),
        );
      },
    );
  }
}

class _SignupButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<SignupBloc, SignupState>(
      buildWhen: (p, c) => p.status != c.status || p.isValid != c.isValid,
      builder: (context, state) {
        return state.status == SignupStatus.loading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, theme.extension<AppSpacing>()!.buttonHeight),
                ),
                onPressed: state.isValid 
                    ? () => context.read<SignupBloc>().add(const SignupSubmitted()) 
                    : null,
                child: const Text('Create Account'),
              );
      },
    );
  }
} 