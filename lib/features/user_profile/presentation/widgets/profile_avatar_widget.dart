/// Placeholder for ProfileAvatarWidget
// import 'package:flutter/material.dart';

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_state.dart';
import 'dart:math';

/// A widget that displays the user's profile avatar and allows them to update it.
class ProfileAvatarWidget extends StatefulWidget {
  final String userId;
  final String? currentAvatarUrl;
  final double radius;
  final bool editable;

  const ProfileAvatarWidget({
    super.key,
    required this.userId,
    this.currentAvatarUrl,
    this.radius = 50,
    this.editable = true,
  });

  @override
  State<ProfileAvatarWidget> createState() => _ProfileAvatarWidgetState();
}

class _ProfileAvatarWidgetState extends State<ProfileAvatarWidget> {
  final ImagePicker _picker = ImagePicker();
  File? _imageFile;

  Future<void> _pickImage() async {
    if (!widget.editable) return;

    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
      // Immediately dispatch update event
      if (mounted && _imageFile != null) {
        context.read<ProfileBloc>().add(
              UpdateAvatar(
                userId: widget.userId,
                imageFile: _imageFile!,
                oldAvatarUrl: widget.currentAvatarUrl,
              ),
            );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdateSuccess) {
          // Clear local image file on successful upload to reflect new URL from state
          setState(() {
            _imageFile = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Avatar updated successfully!')),
          );
        } else if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Avatar update failed: ${state.message}')),
          );
        }
      },
      builder: (context, state) {
        String? displayAvatarUrl = widget.currentAvatarUrl;
        String? displayName = 'User'; // Default display name
        String? userEmail = ''; // Default email

        if (state is ProfileLoaded) {
          displayAvatarUrl = state.profile.avatarUrl;
          displayName = state.profile.displayName ?? state.profile.firstName ?? 'User';
          userEmail = state.profile.email ?? '';
        } else if (state is ProfileUpdateSuccess) {
          displayAvatarUrl = state.updatedProfile.avatarUrl;
          displayName = state.updatedProfile.displayName ?? state.updatedProfile.firstName ?? 'User';
          userEmail = state.updatedProfile.email ?? '';
        } else if (state is ProfileUpdateInProgress && state.currentProfile != null) {
           displayAvatarUrl = state.currentProfile!.avatarUrl;
           displayName = state.currentProfile!.displayName ?? state.currentProfile!.firstName ?? 'User';
           userEmail = state.currentProfile!.email ?? '';
        } else if (state is ProfileInitial && widget.userId.isNotEmpty) {
          // If initial, try to load profile to get name for initials
          // This might cause a loop if not careful, better to pass name if available
          // For now, rely on parent to pass initial name or ProfileBloc to load quickly.
        }

        Widget avatarContent;
        if (_imageFile != null) {
          avatarContent = CircleAvatar(
            radius: widget.radius,
            backgroundImage: FileImage(_imageFile!),
          );
        } else if (displayAvatarUrl != null && displayAvatarUrl.isNotEmpty) {
          avatarContent = CircleAvatar(
            radius: widget.radius,
            backgroundImage: NetworkImage(displayAvatarUrl),
            onBackgroundImageError: (exception, stackTrace) {
              // Fallback to initials if image fails to load
              setState(() { }); // Trigger rebuild to show initials
            },
          );
        } else {
          // Default to initials
          String initials = _getInitials(displayName, userEmail);
          avatarContent = CircleAvatar(
            radius: widget.radius,
            backgroundColor: _avatarColor(displayName), // Generate a color from name/email
            child: Text(
              initials,
              style: TextStyle(fontSize: widget.radius * 0.8, color: Colors.white, fontWeight: FontWeight.bold),
            ),
          );
        }

        return Stack(
          alignment: Alignment.center,
          children: [
            avatarContent,
            if (state is ProfileUpdateInProgress)
              CircularProgressIndicator(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            if (widget.editable && state is! ProfileUpdateInProgress)
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: widget.radius * 0.3,
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    child: Icon(
                      Icons.edit,
                      size: widget.radius * 0.35,
                      color: Theme.of(context).colorScheme.onSecondary,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String _getInitials(String? displayName, String? email) {
    if (displayName != null && displayName.isNotEmpty) {
      List<String> nameParts = displayName.trim().split(' ');
      if (nameParts.length > 1 && nameParts.first.isNotEmpty && nameParts.last.isNotEmpty) {
        return nameParts.first[0].toUpperCase() + nameParts.last[0].toUpperCase();
      } else if (nameParts.first.isNotEmpty) {
        return nameParts.first[0].toUpperCase();
      }
    }
    if (email != null && email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return "U"; // Default User initial
  }

  Color _avatarColor(String? displayName) {
    final String name = displayName?.trim() ?? "Default User";
    final int hash = name.hashCode;
    final theme = Theme.of(context); // Get theme context

    // Cycle through a few theme colors
    final List<Color> themeColors = [
      theme.colorScheme.primaryContainer,
      theme.colorScheme.secondaryContainer,
      theme.colorScheme.tertiaryContainer,
      // Add more if desired, ensuring good contrast with white text
    ];
    
    // Use a color that contrasts well with white text for initials
    // For simplicity, we'll pick one based on hash. Ensure these container colors
    // are defined in your theme to have good contrast with their onContainerColor (usually dark)
    // or, if using white text directly, ensure the container colors themselves are dark enough.
    // Here, we're using white text, so the container colors should be somewhat saturated/dark.
    
    final color = themeColors[hash % themeColors.length];
    
    // Check brightness and adjust if too light for white text (simple check)
    // This is a basic check, a more robust solution would use Color.computeLuminance()
    if (ThemeData.estimateBrightnessForColor(color) == Brightness.light) {
      // If too light, try to find a darker variant or default to primary
      if (theme.colorScheme.primary != color) return theme.colorScheme.primary;
      return theme.colorScheme.secondary; // Fallback
    }
    return color;
  }
} 