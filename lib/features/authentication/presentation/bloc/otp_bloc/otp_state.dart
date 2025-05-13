part of 'otp_bloc.dart';
// Equatable import will be in otp_bloc.dart

enum OtpStatus { initial, loading, success, failure, validationFailure }

class OtpState extends Equatable {
  const OtpState({
    this.status = OtpStatus.initial,
    this.otpCode = '',
    this.isResendEnabled = true, // Control resend button availability
    this.resendCooldownSeconds = 0, // For countdown timer on resend
    this.errorMessage,
  });

  final OtpStatus status;
  final String otpCode;
  final bool isResendEnabled;
  final int resendCooldownSeconds;
  final String? errorMessage;

  OtpState copyWith({
    OtpStatus? status,
    String? otpCode,
    bool? isResendEnabled,
    int? resendCooldownSeconds,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return OtpState(
      status: status ?? this.status,
      otpCode: otpCode ?? this.otpCode,
      isResendEnabled: isResendEnabled ?? this.isResendEnabled,
      resendCooldownSeconds: resendCooldownSeconds ?? this.resendCooldownSeconds,
      errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        otpCode,
        isResendEnabled,
        resendCooldownSeconds,
        errorMessage,
      ];
} 