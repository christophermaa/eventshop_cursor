import 'package:flutter/material.dart';

enum SocialAuthType { google, apple, facebook } // Extend as needed

class SocialAuthButton extends StatelessWidget {
  final SocialAuthType type;
  final VoidCallback onPressed;
  final String text;

  const SocialAuthButton({
    super.key,
    required this.type,
    required this.onPressed,
    required this.text,
  });

  IconData _getIconData(SocialAuthType type) {
    switch (type) {
      case SocialAuthType.google:
        return Icons.g_mobiledata; // Placeholder for Google Icon
      case SocialAuthType.apple:
        return Icons.apple;
      // Add cases for other social types if you have their icons
      default:
        return Icons.login;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: OutlinedButton.icon(
        icon: Icon(_getIconData(type), color: theme.colorScheme.primary),
        label: Text(text, style: TextStyle(color: theme.colorScheme.onSurface)),
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          side: BorderSide(color: theme.colorScheme.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
} 