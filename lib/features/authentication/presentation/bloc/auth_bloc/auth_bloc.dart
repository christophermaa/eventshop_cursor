import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  StreamSubscription<UserModel>? _userSubscription;

  AuthBloc({required AuthRepository authRepository}) 
      : _authRepository = authRepository,
        super(const AuthState.unknown()) {
    on<AuthUserStateChanged>(_onAuthUserStateChanged);
    on<AuthSignOutRequested>(_onAuthSignOutRequested);
    on<AuthUserProfileUpdated>(_onAuthUserProfileUpdated);

    // Subscribe to Supabase auth state changes, then map to UserModel
    _userSubscription = _authRepository.authStateChanges.asyncMap((supabaseUser) async {
      if (supabaseUser != null) {
        try {
          // Fetch full profile information
          return await _authRepository.fetchUserProfile(supabaseUser.id);
        } catch (e) {
          // If profile fetch fails, return a basic user model from auth data
          // This can happen if the profile record isn't created yet or network issue
          return UserModel(id: supabaseUser.id, email: supabaseUser.email);
        }
      } else {
        return UserModel.empty;
      }
    }).listen((user) {
      add(AuthUserStateChanged(user));
    });
  }

  void _onAuthUserStateChanged(AuthUserStateChanged event, Emitter<AuthState> emit) {
    if (event.user.isNotEmpty) {
      // Check onboarding status from the fetched UserModel
      if (event.user.onboardingCompleted) {
        emit(AuthState.authenticated(event.user));
      } else {
        // User is authenticated (has a Supabase session and a basic profile record)
        // but hasn't completed the app-specific onboarding flow.
        emit(AuthState.needsOnboarding(event.user));
      }
    } else {
      emit(const AuthState.unauthenticated());
    }
  }

  void _onAuthSignOutRequested(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    try {
      await _authRepository.signOut();
      // AuthState.unauthenticated will be emitted by the _userSubscription listener
    } catch (e) {
      // Optionally, emit a specific error state or log
      emit(AuthState.unauthenticated(message: e.toString()));
    }
  }

  void _onAuthUserProfileUpdated(AuthUserProfileUpdated event, Emitter<AuthState> emit) {
    if (event.user.isNotEmpty) {
      // Re-evaluate onboarding status with the new user data
      if (event.user.onboardingCompleted) {
        emit(AuthState.authenticated(event.user));
      } else {
        emit(AuthState.needsOnboarding(event.user)); 
      }
    } else {
      emit(const AuthState.unauthenticated(message: "User profile updated but user became empty."));
    }
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
} 