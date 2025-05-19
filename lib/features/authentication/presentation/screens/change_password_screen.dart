import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/change_password_bloc/change_password_bloc.dart';
import '../widgets/auth_form_field.dart';
import '../../../../shared/widgets/app_bars/custom_app_bar.dart';
import '../../../../shared/widgets/navigation/main_scaffold.dart';

class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppSpacing spacing = theme.extension<AppSpacing>()!;
    final TextTheme textTheme = theme.textTheme;
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: CustomAppBar(
          // This screen is typically accessed from within the app when logged in,
          // so it might be part of a ShellRoute or pushed onto the navigator stack.
          // If part of ShellRoute, CustomAppBar with menu button is fine.
          // If pushed, it might have a back button automatically or need one explicitly.
          mobileTitleText: 'Change Password',
          onMenuPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              // Fallback to opening drawer if it can't pop (e.g., if it's a root page in a shell)
              MainScaffoldAccess.of(context)?.openDrawer();
            }
          },
          // To show a back arrow if not in a shell or if preferred:
          // Natively, if pushed, AppBar usually shows a back button.
          // CustomAppBar might need a `showBackButton` prop or similar logic.
          // For simplicity, relying on drawer or existing navigation patterns.
      ),
      body: BlocListener<ChangePasswordBloc, ChangePasswordState>(
        listener: (context, state) {
          if (state.status == ChangePasswordStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'Failed to change password.')));
          } else if (state.status == ChangePasswordStatus.success) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(content: Text('Password changed successfully!')));
            if (context.canPop()) context.pop(); // Go back after success
          } else if (state.status == ChangePasswordStatus.validationFailure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.errorMessage ?? 'Please check your input.')));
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
                    'Update Your Password',
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.xl),
                  _CurrentPasswordInput(),
                  SizedBox(height: spacing.m),
                  _NewPasswordInput(),
                  SizedBox(height: spacing.m),
                  _ConfirmPasswordInput(),
                  SizedBox(height: spacing.l),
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

// Current Password Input Field
class _CurrentPasswordInput extends StatefulWidget {
  const _CurrentPasswordInput({super.key});

  @override
  State<_CurrentPasswordInput> createState() => _CurrentPasswordInputState();
}

class _CurrentPasswordInputState extends State<_CurrentPasswordInput> {
  bool _obscureText = true;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<ChangePasswordBloc>().state.currentPassword);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (p, c) => p.currentPassword != c.currentPassword,
      listener: (context, state) {
        if (_controller.text != state.currentPassword) {
          _controller.text = state.currentPassword;
        }
      },
      buildWhen: (p, c) => p.currentPassword != c.currentPassword || 
                           (c.status == ChangePasswordStatus.validationFailure && p.status != ChangePasswordStatus.validationFailure),
      builder: (context, state) {
        return AuthFormField(
          controller: _controller,
          labelText: 'Current Password',
          hintText: 'Enter your current password',
          obscureText: _obscureText,
          onChanged: (password) => context.read<ChangePasswordBloc>().add(ChangePasswordCurrentPasswordChanged(password)),
          prefixIcon: Icons.lock_outline,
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
          validator: (_) {
            if (state.status == ChangePasswordStatus.validationFailure && state.currentPassword.isEmpty) {
              return state.errorMessage;
            }
            return null;
          },
        );
      },
    );
  }
}

class _NewPasswordInput extends StatefulWidget {
  const _NewPasswordInput({super.key});

  @override
  State<_NewPasswordInput> createState() => _NewPasswordInputState();
}

class _NewPasswordInputState extends State<_NewPasswordInput> {
  bool _obscureText = true;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<ChangePasswordBloc>().state.newPassword);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (p, c) => p.newPassword != c.newPassword,
      listener: (context, state) {
        if (_controller.text != state.newPassword) {
          _controller.text = state.newPassword;
        }
      },
      buildWhen: (p, c) => p.newPassword != c.newPassword || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          controller: _controller,
          labelText: 'New Password',
          hintText: 'Enter new password (min 8 chars, complex)',
          obscureText: _obscureText,
          onChanged: (password) => context.read<ChangePasswordBloc>().add(ChangePasswordNewPasswordChanged(password)),
          prefixIcon: Icons.lock_reset_outlined,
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
          validator: (_) {
            return null;
          },
        );
      },
    );
  }
}

class _ConfirmPasswordInput extends StatefulWidget {
  const _ConfirmPasswordInput({super.key});

  @override
  State<_ConfirmPasswordInput> createState() => _ConfirmPasswordInputState();
}

class _ConfirmPasswordInputState extends State<_ConfirmPasswordInput> {
  bool _obscureText = true;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: context.read<ChangePasswordBloc>().state.confirmPassword);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ChangePasswordBloc, ChangePasswordState>(
      listenWhen: (p, c) => p.confirmPassword != c.confirmPassword,
      listener: (context, state) {
        if (_controller.text != state.confirmPassword) {
          _controller.text = state.confirmPassword;
        }
      },
      buildWhen: (p, c) => p.confirmPassword != c.confirmPassword || p.newPassword != c.newPassword || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          controller: _controller,
          labelText: 'Confirm New Password',
          hintText: 'Re-enter your new password',
          obscureText: _obscureText,
          onChanged: (password) => context.read<ChangePasswordBloc>().add(ChangePasswordConfirmPasswordChanged(password)),
          prefixIcon: Icons.lock_reset_outlined,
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
          validator: (_) {
            return null;
          },
        );
      },
    );
  }
}

class _SubmitButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppSpacing spacing = Theme.of(context).extension<AppSpacing>()!;
    return BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
      builder: (context, state) {
        return state.status == ChangePasswordStatus.loading
            ? const Center(child: CircularProgressIndicator())
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, spacing.buttonHeight),
                ),
                onPressed: state.isValid 
                    ? () => context.read<ChangePasswordBloc>().add(const ChangePasswordSubmitted())
                    : null,
                child: const Text('Change Password'),
              );
      },
    );
  }
} 