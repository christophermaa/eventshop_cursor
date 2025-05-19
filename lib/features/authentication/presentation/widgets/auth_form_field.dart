import 'package:flutter/material.dart';

class AuthFormField extends StatelessWidget {
  final String labelText;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIconWidget;
  final TextInputType keyboardType;
  final bool obscureText;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final VoidCallback? onEditingComplete;

  const AuthFormField({
    super.key,
    required this.labelText,
    this.hintText,
    this.prefixIcon,
    this.suffixIconWidget,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.onChanged,
    this.validator,
    this.controller,
    this.focusNode,
    this.textInputAction,
    this.onEditingComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        decoration: InputDecoration(
          labelText: labelText,
          hintText: hintText,
          prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
          suffixIcon: suffixIconWidget,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          // Using theme's inputDecorationTheme as a base
        ),
        keyboardType: keyboardType,
        obscureText: obscureText,
        onChanged: onChanged,
        validator: validator,
        textInputAction: textInputAction,
        onEditingComplete: onEditingComplete,
        style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurface),
      ),
    );
  }
} 