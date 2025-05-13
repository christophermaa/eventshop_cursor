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
                  // Current Password (Optional, as Supabase doesn't require it for logged-in user password change)
                  // _CurrentPasswordInput(), 
                  // SizedBox(height: spacing.m),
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

// Optional: Field for current password if we want to enforce it client-side
// class _CurrentPasswordInput extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
//       buildWhen: (p, c) => p.currentPassword != c.currentPassword,
//       builder: (context, state) {
//         return AuthFormField(
//           labelText: 'Current Password',
//           obscureText: true,
//           onChanged: (password) => context.read<ChangePasswordBloc>().add(ChangePasswordCurrentPasswordChanged(password)),
//           prefixIcon: Icons.lock_outline,
//         );
//       },
//     );
//   }
// }

class _NewPasswordInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
      buildWhen: (p, c) => p.newPassword != c.newPassword || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'New Password',
          hintText: 'Enter new password (min 6 characters)',
          obscureText: true,
          onChanged: (password) => context.read<ChangePasswordBloc>().add(ChangePasswordNewPasswordChanged(password)),
          prefixIcon: Icons.lock_reset_outlined,
          // Simple error display, can be enhanced
          validator: (_) {
            if (state.status == ChangePasswordStatus.validationFailure && 
                state.newPassword.isNotEmpty && 
                state.newPassword.length < 6) {
              return 'Password must be at least 6 characters.';
            }
            return null;
          },
        );
      },
    );
  }
}

class _ConfirmPasswordInput extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
      buildWhen: (p, c) => p.confirmPassword != c.confirmPassword || p.newPassword != c.newPassword || p.status != c.status,
      builder: (context, state) {
        return AuthFormField(
          labelText: 'Confirm New Password',
          hintText: 'Re-enter new password',
          obscureText: true,
          onChanged: (password) => context.read<ChangePasswordBloc>().add(ChangePasswordConfirmPasswordChanged(password)),
          prefixIcon: Icons.lock_reset_outlined,
          validator: (_) {
            if (state.status == ChangePasswordStatus.validationFailure &&
                state.confirmPassword.isNotEmpty &&
                state.newPassword != state.confirmPassword) {
              return 'Passwords do not match.';
            }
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