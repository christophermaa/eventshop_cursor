/// Placeholder for ProfileSummaryWidget
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_state.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/widgets/profile_avatar_widget.dart';

/// A widget that displays a summary of the user's profile information,
/// including avatar, name, and email.
class ProfileSummaryWidget extends StatelessWidget {
  final String userId; // Required for ProfileAvatarWidget
  final bool avatarEditable;

  const ProfileSummaryWidget({super.key, required this.userId, this.avatarEditable = false});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String name = 'User Name';
        String email = 'user.email@example.com';
        String? avatarUrl;
        // Determine the source of truth for profile data based on the current state
        if (state is ProfileLoaded) {
          name = "${state.profile.firstName ?? ''} ${state.profile.lastName ?? ''}".trim();
          if (name.isEmpty) name = 'N/A';
          email = state.profile.email ?? 'No email provided';
          avatarUrl = state.profile.avatarUrl;
        } else if (state is ProfileUpdateSuccess) {
          name = "${state.updatedProfile.firstName ?? ''} ${state.updatedProfile.lastName ?? ''}".trim();
           if (name.isEmpty) name = 'N/A';
          email = state.updatedProfile.email ?? 'No email provided';
          avatarUrl = state.updatedProfile.avatarUrl;
        } else if (state is ProfileUpdateInProgress && state.currentProfile != null) {
          name = "${state.currentProfile!.firstName ?? ''} ${state.currentProfile!.lastName ?? ''}".trim();
           if (name.isEmpty) name = 'N/A';
          email = state.currentProfile!.email ?? 'No email provided';
          avatarUrl = state.currentProfile!.avatarUrl;
        } else if (state is ProfileLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is ProfileInitial) {
          // You might want to trigger LoadProfile event here if not already triggered elsewhere
          // For now, show placeholder or a loading indicator
          return const Center(child: Text('Loading profile...'));
        } else if (state is ProfileError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 40),
                const SizedBox(height: 8),
                Text('Error: ${state.message}', textAlign: TextAlign.center),
                 const SizedBox(height: 8),
                // Optionally, add a retry button
                // ElevatedButton(onPressed: () => context.read<ProfileBloc>().add(LoadProfile(userId)), child: Text('Retry'))
              ],
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProfileAvatarWidget(
                userId: userId, 
                currentAvatarUrl: avatarUrl, 
                radius: 60,
                editable: avatarEditable,
              ),
              const SizedBox(height: 16),
              Text(
                name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
} 