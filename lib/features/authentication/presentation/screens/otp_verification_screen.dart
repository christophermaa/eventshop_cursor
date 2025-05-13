import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/navigation/route_names.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/auth_bloc/auth_bloc.dart'; // To potentially update auth state or listen
import '../bloc/otp_bloc/otp_bloc.dart';
import '../widgets/otp_input_widget.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String? email; // Email passed from SignupScreen

  const OtpVerificationScreen({super.key, this.email});

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();

  @override
  void dispose() {
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    if (widget.email == null || widget.email!.isEmpty) {
      // Handle case where email is not passed - perhaps pop or show error
      // For now, showing a placeholder, but you should navigate back or handle error.
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Email not provided for OTP verification.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Email'),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: BlocListener<OtpBloc, OtpState>(
        listener: (context, state) {
          if (state.status == OtpStatus.failure) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(state.errorMessage ?? 'OTP Verification Failed')),
              );
          } else if (state.status == OtpStatus.success) {
            // AuthBloc will listen to Supabase auth changes and redirect accordingly
            // (to onboarding or main app based on profile status)
            // No explicit navigation here, rely on AuthBloc + GoRouter redirect
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(content: Text('Email Verified Successfully!')),
              );
            // The GoRouter redirect based on AuthBloc state should handle next steps.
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
                    'Enter Verification Code',
                    style: textTheme.headlineMedium?.copyWith(color: colorScheme.primary),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.s),
                  Text(
                    'A 6-digit code has been sent to\n${widget.email}',
                    style: textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.xl),
                  OtpInputWidget(
                    controller: _otpController,
                    focusNode: _otpFocusNode,
                    onChanged: (code) {
                      context.read<OtpBloc>().add(OtpCodeChanged(code));
                    },
                    onCompleted: (pin) {
                      if (widget.email != null) {
                        context.read<OtpBloc>().add(OtpSubmitted(email: widget.email!));
                      }
                    },
                  ),
                  SizedBox(height: spacing.l),
                  BlocBuilder<OtpBloc, OtpState>(
                    builder: (context, state) {
                      if (state.status == OtpStatus.loading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: Size(double.infinity, spacing.buttonHeight),
                        ),
                        onPressed: state.otpCode.length == 6 && widget.email != null
                            ? () => context.read<OtpBloc>().add(OtpSubmitted(email: widget.email!))
                            : null,
                        child: const Text('Verify Code'),
                      );
                    },
                  ),
                  SizedBox(height: spacing.l),
                  _ResendOtpButton(email: widget.email!),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResendOtpButton extends StatelessWidget {
  final String email;
  const _ResendOtpButton({required this.email});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return BlocBuilder<OtpBloc, OtpState>(
      builder: (context, state) {
        if (!state.isResendEnabled && state.resendCooldownSeconds > 0) {
          return TextButton(
            onPressed: null,
            child: Text(
              'Resend code in ${state.resendCooldownSeconds}s',
              style: textTheme.bodyMedium?.copyWith(color: Theme.of(context).disabledColor),
            ),
          );
        }
        return TextButton(
          onPressed: state.isResendEnabled
              ? () => context.read<OtpBloc>().add(OtpResendRequested(email: email))
              : null,
          child: const Text('Resend Code'),
        );
      },
    );
  }
} 