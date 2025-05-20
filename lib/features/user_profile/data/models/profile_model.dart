import 'package:equatable/equatable.dart';

/// Represents the public and private information of a user.
/// This model is based on the `profiles` table in the database.
class ProfileModel extends Equatable {
  final String id;
  final String? email; // Email might be primarily from auth, but useful here.
  final String? username; // Added: typically a unique, user-chosen identifier
  final String? displayName; // Added: a user-friendly name, can be non-unique
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String? phoneNumber;
  final DateTime? phoneVerifiedAt;
  final DateTime? dateOfBirth;
  final String? bio;
  final String? homeCity;
  final String? homeCountryCode;
  final Map<String, dynamic>? addressPrimary; // JSONB field
  final bool onboardingCompleted;
  final DateTime? termsAcceptedAt;
  final DateTime? privacyPolicyAcceptedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const ProfileModel({
    required this.id,
    this.email,
    this.username, // Added
    this.displayName, // Added
    this.firstName,
    this.lastName,
    this.avatarUrl,
    this.phoneNumber,
    this.phoneVerifiedAt,
    this.dateOfBirth,
    this.bio,
    this.homeCity,
    this.homeCountryCode,
    this.addressPrimary,
    required this.onboardingCompleted,
    this.termsAcceptedAt,
    this.privacyPolicyAcceptedAt,
    this.createdAt,
    this.updatedAt,
  });

  /// Creates a [ProfileModel] from a JSON object.
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String,
      email: json['email'] as String?,
      username: json['username'] as String?, // Added
      displayName: json['display_name'] as String?, // Added
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      phoneNumber: json['phone_number'] as String?,
      phoneVerifiedAt: json['phone_verified_at'] == null
          ? null
          : DateTime.tryParse(json['phone_verified_at'] as String),
      dateOfBirth: json['date_of_birth'] == null
          ? null
          : DateTime.tryParse(json['date_of_birth'] as String),
      bio: json['bio'] as String?,
      homeCity: json['home_city'] as String?,
      homeCountryCode: json['home_country_code'] as String?,
      addressPrimary: json['address_primary'] == null 
          ? null 
          : Map<String, dynamic>.from(json['address_primary'] as Map),
      onboardingCompleted: json['onboarding_completed'] as bool? ?? false,
      termsAcceptedAt: json['terms_accepted_at'] == null
          ? null
          : DateTime.tryParse(json['terms_accepted_at'] as String),
      privacyPolicyAcceptedAt: json['privacy_policy_accepted_at'] == null
          ? null
          : DateTime.tryParse(json['privacy_policy_accepted_at'] as String),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.tryParse(json['updated_at'] as String),
    );
  }

  /// Converts this [ProfileModel] to a JSON object.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (email != null) 'email': email,
      if (username != null) 'username': username, // Added
      if (displayName != null) 'display_name': displayName, // Added
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (phoneVerifiedAt != null) 'phone_verified_at': phoneVerifiedAt?.toIso8601String(),
      if (dateOfBirth != null) 'date_of_birth': dateOfBirth?.toIso8601String().substring(0,10), // Date only
      if (bio != null) 'bio': bio,
      if (homeCity != null) 'home_city': homeCity,
      if (homeCountryCode != null) 'home_country_code': homeCountryCode,
      if (addressPrimary != null) 'address_primary': addressPrimary,
      'onboarding_completed': onboardingCompleted,
      if (termsAcceptedAt != null) 'terms_accepted_at': termsAcceptedAt?.toIso8601String(),
      if (privacyPolicyAcceptedAt != null) 'privacy_policy_accepted_at': privacyPolicyAcceptedAt?.toIso8601String(),
      // createdAt and updatedAt are usually handled by the database.
    };
  }
  
  /// Creates a copy of this [ProfileModel] but with the given fields replaced with new values.
  ProfileModel copyWith({
    String? id,
    String? email,
    String? username, // Added
    String? displayName, // Added
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String? phoneNumber,
    DateTime? phoneVerifiedAt,
    DateTime? dateOfBirth,
    String? bio,
    String? homeCity,
    String? homeCountryCode,
    Map<String, dynamic>? addressPrimary,
    bool? onboardingCompleted,
    DateTime? termsAcceptedAt,
    DateTime? privacyPolicyAcceptedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username, // Added
      displayName: displayName ?? this.displayName, // Added
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      phoneVerifiedAt: phoneVerifiedAt ?? this.phoneVerifiedAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bio: bio ?? this.bio,
      homeCity: homeCity ?? this.homeCity,
      homeCountryCode: homeCountryCode ?? this.homeCountryCode,
      addressPrimary: addressPrimary ?? this.addressPrimary,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      termsAcceptedAt: termsAcceptedAt ?? this.termsAcceptedAt,
      privacyPolicyAcceptedAt: privacyPolicyAcceptedAt ?? this.privacyPolicyAcceptedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        username, // Added
        displayName, // Added
        firstName,
        lastName,
        avatarUrl,
        phoneNumber,
        phoneVerifiedAt,
        dateOfBirth,
        bio,
        homeCity,
        homeCountryCode,
        addressPrimary,
        onboardingCompleted,
        termsAcceptedAt,
        privacyPolicyAcceptedAt,
        createdAt,
        updatedAt,
      ];
} 