part of 'otp_bloc.dart';
// Equatable import will be in otp_bloc.dart

abstract class OtpEvent extends Equatable {
  const OtpEvent();

  @override
  List<Object> get props => [];
}

/// Event triggered when the OTP code input changes.
class OtpCodeChanged extends OtpEvent {
  const OtpCodeChanged(this.otpCode);
  final String otpCode;

  @override
  List<Object> get props => [otpCode];
}

/// Event triggered when the user submits the entered OTP.
class OtpSubmitted extends OtpEvent {
  final String email; // Email is needed to verify OTP against the correct user
  const OtpSubmitted({required this.email});

  @override
  List<Object> get props => [email];
}

/// Event triggered when the user requests a new OTP to be sent (optional).
class OtpResendRequested extends OtpEvent {
  final String email; 
  const OtpResendRequested({required this.email});

  @override
  List<Object> get props => [email];
} 