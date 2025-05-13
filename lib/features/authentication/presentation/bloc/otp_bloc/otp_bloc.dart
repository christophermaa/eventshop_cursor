import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show OtpType, OtpVerificationType;
import '../../../data/repositories/auth_repository.dart';

part 'otp_event.dart';
part 'otp_state.dart';

const int _otpResendCooldownDuration = 60; // seconds

class OtpBloc extends Bloc<OtpEvent, OtpState> {
  final AuthRepository _authRepository;
  Timer? _resendCooldownTimer;

  OtpBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const OtpState()) {
    on<OtpCodeChanged>(_onOtpCodeChanged);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<OtpResendRequested>(_onOtpResendRequested);
  }

  void _onOtpCodeChanged(OtpCodeChanged event, Emitter<OtpState> emit) {
    // Basic validation: OTP is usually 6 digits
    // bool isValidOtp = event.otpCode.length == 6 && int.tryParse(event.otpCode) != null;
    emit(state.copyWith(otpCode: event.otpCode, status: OtpStatus.initial, clearErrorMessage: true));
  }

  Future<void> _onOtpSubmitted(OtpSubmitted event, Emitter<OtpState> emit) async {
    if (event.email.isEmpty) {
      emit(state.copyWith(status: OtpStatus.failure, errorMessage: "Email not provided for OTP verification."));
      return;
    }
    if (state.otpCode.length != 6) {
      emit(state.copyWith(status: OtpStatus.validationFailure, errorMessage: "Please enter a 6-digit OTP."));
      return;
    }

    emit(state.copyWith(status: OtpStatus.loading, clearErrorMessage: true));
    try {
      await _authRepository.verifyOtp(
        email: event.email,
        token: state.otpCode,
        type: OtpVerificationType.emailConfirmation,
      );
      // If verifyOtp is successful, the AuthBloc's authStateChanges stream will pick up the new auth state.
      // This should then trigger navigation to onboarding or main app via GoRouter's redirect logic.
      emit(state.copyWith(status: OtpStatus.success));
    } catch (e) {
      emit(state.copyWith(status: OtpStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> _onOtpResendRequested(OtpResendRequested event, Emitter<OtpState> emit) async {
    if (!state.isResendEnabled) return;

    emit(state.copyWith(isResendEnabled: false, resendCooldownSeconds: _otpResendCooldownDuration, clearErrorMessage: true));
    _startResendCooldownTimer(emit);

    try {
      // Use the new resendOtp method from the repository.
      // For initial email confirmation after signup, the type is emailConfirmation.
      await _authRepository.resendOtp(email: event.email, type: OtpVerificationType.emailConfirmation);
      
      print("OTP Resend Requested and processed for ${event.email}.");

    } catch (e) {
      print("Error requesting OTP resend: $e");
      _resendCooldownTimer?.cancel();
      emit(state.copyWith(isResendEnabled: true, resendCooldownSeconds: 0, errorMessage: "Failed to resend OTP. Please try again later."));
    }
  }

  void _startResendCooldownTimer(Emitter<OtpState> emit) {
    _resendCooldownTimer?.cancel(); // Cancel any existing timer
    int seconds = _otpResendCooldownDuration;
    _resendCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      seconds--;
      if (seconds >= 0) {
        emit(state.copyWith(resendCooldownSeconds: seconds, isResendEnabled: false));
      } else {
        timer.cancel();
        emit(state.copyWith(isResendEnabled: true, resendCooldownSeconds: 0));
      }
    });
  }

  @override
  Future<void> close() {
    _resendCooldownTimer?.cancel();
    return super.close();
  }
} 