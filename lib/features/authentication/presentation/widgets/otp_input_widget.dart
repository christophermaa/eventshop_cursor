import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Added for HapticFeedbackType
import 'package:pinput/pinput.dart'; // Import pinput
import '../../../../core/theme/app_theme.dart'; // Corrected path

class OtpInputWidget extends StatelessWidget {
  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final bool readOnly;

  const OtpInputWidget({
    super.key,
    this.length = 6,
    required this.onChanged,
    this.onCompleted,
    this.controller,
    this.focusNode,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final colorScheme = theme.colorScheme;

    // Default Pinput theme, can be customized further
    final defaultPinTheme = PinTheme(
      width: 50,
      height: 55,
      textStyle: theme.textTheme.headlineSmall?.copyWith(color: colorScheme.onSurface),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest, // M3 color
        borderRadius: BorderRadius.circular(spacing.borderRadiusMedium),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: colorScheme.primary, width: 2),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: colorScheme.error, width: 2),
      ),
       textStyle: theme.textTheme.headlineSmall?.copyWith(color: colorScheme.error),
    );
    
    final submittedPinTheme = defaultPinTheme.copyWith(
       decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: colorScheme.primary, width: 1),
        color: colorScheme.primaryContainer.withOpacity(0.1)
      ),
    );

    return Pinput(
      length: length,
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      onCompleted: onCompleted,
      readOnly: readOnly,
      autofocus: true,
      hapticFeedbackType: HapticFeedbackType.lightImpact,
      defaultPinTheme: defaultPinTheme,
      focusedPinTheme: focusedPinTheme,
      errorPinTheme: errorPinTheme, 
      submittedPinTheme: submittedPinTheme,
      // You can customize cursor, error text style, etc.
      // validator: (s) {
      //   return s == '222222' ? null : 'Pin is incorrect';
      // },
      // pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
      // showCursor: true,
    );
  }
} 