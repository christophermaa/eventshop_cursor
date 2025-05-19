import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart'; // Assuming you have this for signup route
import '../../../../core/theme/app_theme.dart'; // For AppSpacing
import '../bloc/auth_bloc/auth_bloc.dart';
import '../bloc/login_bloc/login_bloc.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/social_auth_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.goNamed(RouteNames.discovery), // Corrected to RouteNames.discovery
        ),
        title: const Text('Login'), // Optional: Add a title
        backgroundColor: Colors.transparent, // Optional: Make AppBar transparent if it sits over a colored background
        elevation: 0, // Optional: Remove shadow
      ),
      body: BlocListener<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.status == LoginStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'Login Failed')),
              );
          }
          // AuthBloc will handle navigation on successful login via its own listener on auth state changes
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
                    'Welcome Back!',
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.s),
                  Text(
                    'Log in to continue your journey.',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.xl),
                  _EmailInput(),
                  SizedBox(height: spacing.m),
                  _PasswordInput(),
                  SizedBox(height: spacing.m),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        context.pushNamed(RouteNames.forgotPassword);
                      },
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                  SizedBox(height: spacing.l),
                  _LoginButton(),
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
                  _GoogleLoginButton(),
                  SizedBox(height: spacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?", style: textTheme.bodyMedium),
                      TextButton(
                        onPressed: () {
                           context.pushNamed(RouteNames.signup); // Assumes signup is a named route
                        },
                        child: const Text('Sign Up'),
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

class _EmailInput extends StatefulWidget {
  const _EmailInput({super.key});

  @override
  State<_EmailInput> createState() => _EmailInputState();
}

class _EmailInputState extends State<_EmailInput> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<LoginBloc>().state.email);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listenWhen: (previous, current) => previous.email != current.email,
      listener: (context, state) {
        if (_controller.text != state.email) {
          _controller.text = state.email;
        }
      },
      buildWhen: (previous, current) => previous.email != current.email || previous.status != current.status,
      builder: (context, state) {
        return AuthFormField(
          controller: _controller,
          labelText: 'Email',
          hintText: 'you@example.com',
          prefixIcon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          onChanged: (email) => context.read<LoginBloc>().add(LoginEmailChanged(email)),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter your email';
            if (!value.contains('@')) return 'Please enter a valid email';
            return null;
          },
          textInputAction: TextInputAction.next,
        );
      },
    );
  }
}

class _PasswordInput extends StatefulWidget {
  const _PasswordInput({super.key});

  @override
  State<_PasswordInput> createState() => _PasswordInputState();
}

class _PasswordInputState extends State<_PasswordInput> {
  late final TextEditingController _controller;
  bool _obscureText = true; // Added to manage password visibility

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<LoginBloc>().state.password);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginBloc, LoginState>(
      listenWhen: (previous, current) => previous.password != current.password,
      listener: (context, state) {
        if (_controller.text != state.password) {
          _controller.text = state.password;
        }
      },
      buildWhen: (previous, current) => previous.password != current.password || previous.status != current.status,
      builder: (context, state) {
        return AuthFormField(
          controller: _controller,
          labelText: 'Password',
          prefixIcon: Icons.lock_outline,
          obscureText: _obscureText, // Bind to local state
          onChanged: (password) => context.read<LoginBloc>().add(LoginPasswordChanged(password)),
          validator: (value) {
            if (value == null || value.isEmpty) return 'Please enter your password';
            // The 6 char validation is from the original LoginScreen, not from ChangePassword complexity rules
            if (value.length < 6) return 'Password must be at least 6 characters';
            return null;
          },
          textInputAction: TextInputAction.done,
          onEditingComplete: () => context.read<LoginBloc>().add(const LoginSubmitted()),
          suffixIconWidget: IconButton(
            icon: Icon(
              _obscureText ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          ),
        );
      },
    );
  }
}

class _LoginButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<LoginBloc, LoginState>(
      buildWhen: (previous, current) => previous.status != current.status || previous.isValid != current.isValid,
      builder: (context, state) {
        return state.status == LoginStatus.loading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, theme.extension<AppSpacing>()!.buttonHeight),
                ),
                onPressed: state.isValid 
                    ? () => context.read<LoginBloc>().add(const LoginSubmitted()) 
                    : null, // Button disabled if form not valid
                child: const Text('Log In'),
              );
      },
    );
  }
}

class _GoogleLoginButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginBloc, LoginState>(
       buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        return state.status == LoginStatus.loading && state.email.isEmpty // Show loading only if not email/pass loading
            ? const SizedBox.shrink() // Or a smaller specific loader
            : SocialAuthButton(
                type: SocialAuthType.google,
                text: 'Continue with Google',
                onPressed: () => context.read<LoginBloc>().add(const LoginWithGoogleRequested()),
              );
      },
    );
  }
} 