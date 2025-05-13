import 'package:equatable/equatable.dart';

/// Represents the application's user.
class UserModel extends Equatable {
  final String id;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final bool onboardingCompleted;
  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final String? homeCity;
  // Add other fields like phone_number, date_of_birth if needed directly in UserModel
  // or fetch them separately when required.

  const UserModel({
    required this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    this.onboardingCompleted = false,
    this.phoneNumber,
    this.dateOfBirth,
    this.homeCity,
  });

  /// Creates an empty user.
  static const empty = UserModel(id: '');

  /// Convenience getter to determine if the current user is empty.
  bool get isEmpty => this == UserModel.empty;

  /// Convenience getter to determine if the current user is not empty.
  bool get isNotEmpty => this != UserModel.empty;

  // Helper to get a display name
  String get displayName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    if (firstName != null) {
      return firstName!;
    }
    if (lastName != null) {
      return lastName!;
    }
    return email ?? 'User';
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? avatarUrl,
    bool? onboardingCompleted,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? homeCity,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      homeCity: homeCity ?? this.homeCity,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      email: map['email'] as String?,
      firstName: map['first_name'] as String?,
      lastName: map['last_name'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      onboardingCompleted: map['onboarding_completed'] as bool? ?? false,
      phoneNumber: map['phone_number'] as String?,
      dateOfBirth: map['date_of_birth'] != null ? DateTime.parse(map['date_of_birth'] as String) : null,
      homeCity: map['home_city'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      // id is usually not part of the map to update, but passed separately
      if (email != null) 'email': email,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'onboarding_completed': onboardingCompleted,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth!.toIso8601String(),
      if (homeCity != null) 'home_city': homeCity,
    };
  }

  @override
  List<Object?> get props => [
        id,
        email,
        firstName,
        lastName,
        avatarUrl,
        onboardingCompleted,
        phoneNumber,
        dateOfBirth,
        homeCity,
      ];
} 