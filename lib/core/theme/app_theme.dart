import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui' show lerpDouble;


// Nordic Inspired Seed Colors
const Color _seedColorLight = Color(0xFF3A7A74); // Muted Teal/Green for Light Theme
const Color _seedColorDark = Color(0xFF67C5BA);  // Lighter Teal for Dark Theme

// Accent color (can be the same as primary or different)
const Color _secondarySeedColorLight = Color(0xFFD98461); // Muted Terracotta for Light Theme
const Color _secondarySeedColorDark = Color(0xFFE8A381);  // Lighter Terracotta for Dark Theme

class AppTheme {
  AppTheme._(); // Private constructor

  // --- Text Theme Helper ---
  static TextTheme _buildTextTheme(TextTheme base, Color primaryTextColor, Color secondaryTextColor) {
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(color: primaryTextColor),
      displayMedium: base.displayMedium?.copyWith(color: primaryTextColor),
      displaySmall: base.displaySmall?.copyWith(color: primaryTextColor),
      headlineLarge: base.headlineLarge?.copyWith(color: primaryTextColor),
      headlineMedium: base.headlineMedium?.copyWith(color: primaryTextColor),
      headlineSmall: base.headlineSmall?.copyWith(color: primaryTextColor),
      titleLarge: base.titleLarge?.copyWith(color: primaryTextColor),
      titleMedium: base.titleMedium?.copyWith(color: primaryTextColor),
      titleSmall: base.titleSmall?.copyWith(color: primaryTextColor),
      labelLarge: base.labelLarge?.copyWith(color: primaryTextColor),
      labelMedium: base.labelMedium?.copyWith(color: primaryTextColor),
      labelSmall: base.labelSmall?.copyWith(color: primaryTextColor),
      bodyLarge: base.bodyLarge?.copyWith(color: primaryTextColor),
      bodyMedium: base.bodyMedium?.copyWith(color: primaryTextColor),
      bodySmall: base.bodySmall?.copyWith(color: secondaryTextColor),
    ).apply(
      fontFamily: GoogleFonts.inter().fontFamily,
    );
  }

  // --- Light Theme ---
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColorLight,
      secondary: _secondarySeedColorLight,
      brightness: Brightness.light,
      // You can further fine-tune colors here if needed, but fromSeed handles most.
      // Example: surface: Colors.white, background: Color(0xFFF5F5F5),
    );

    final baseTextTheme = _buildTextTheme(
      Typography.material2021(platform: TargetPlatform.android).black, // Base M3 typography
      colorScheme.onSurface, // Primary text color
      colorScheme.onSurfaceVariant, // Secondary text color (often a bit muted)
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme.copyWith(
        surfaceTint: Colors.transparent, // Common M3 adjustment
      ),
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: colorScheme.surface, 
        foregroundColor: colorScheme.onSurface, 
        titleTextStyle: baseTextTheme.headlineSmall,
        scrolledUnderElevation: 0.5, // Subtle elevation on scroll
        surfaceTintColor: colorScheme.surfaceTint,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: colorScheme.surfaceContainerLowest, // Use M3 surface container colors
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16), // Slightly taller buttons
          textStyle: baseTextTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)), // More rounded
          elevation: 2, // Subtle elevation
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.outline, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: baseTextTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: baseTextTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest, // M3 standard for filled fields
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), // Consistent rounding
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant), // Subtle border
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        hintStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        labelStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant), 
        floatingLabelStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.primary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        errorStyle: baseTextTheme.bodySmall?.copyWith(color: colorScheme.error),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondaryContainer,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: baseTextTheme.labelMedium?.copyWith(color: colorScheme.onSecondaryContainer),
        secondaryLabelStyle: baseTextTheme.labelMedium?.copyWith(color: colorScheme.onPrimaryContainer),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none, // Chips often look cleaner without a border in M3
        checkmarkColor: colorScheme.onPrimaryContainer,
        iconTheme: IconThemeData(color: colorScheme.onSecondaryContainer, size: 18),
      ),
      //Dialog theme updates due to Flutter SDK breaking changes, please review and updated as needed
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh, // M3 dialog surface
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), // Softer corners
        titleTextStyle: baseTextTheme.headlineSmall?.copyWith(color: colorScheme.onSurface),
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppSpacing(), // Assuming AppSpacing doesn't rely on old hardcoded colors
      ],
      // Add other component themes as needed, using colorScheme properties
      // e.g. tabBarTheme, bottomNavigationBarTheme, sliderTheme
    );
  }

  // --- Dark Theme ---
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColorDark,
      secondary: _secondarySeedColorDark,
      brightness: Brightness.dark,
      // Example: surface: Color(0xFF2C2C2C), background: Color(0xFF1E1E1E),
    );

    final baseTextTheme = _buildTextTheme(
      Typography.material2021(platform: TargetPlatform.android).white, // Base M3 typography for dark
      colorScheme.onSurface,
      colorScheme.onSurfaceVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme.copyWith(
        surfaceTint: Colors.transparent,
      ),
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: baseTextTheme.headlineSmall,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: colorScheme.surfaceTint,
      ),
      cardTheme: CardThemeData(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: baseTextTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          elevation: 2,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          side: BorderSide(color: colorScheme.outline, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          textStyle: baseTextTheme.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: baseTextTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        hintStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        labelStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.onSurfaceVariant),
        floatingLabelStyle: baseTextTheme.bodyLarge?.copyWith(color: colorScheme.primary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        errorStyle: baseTextTheme.bodySmall?.copyWith(color: colorScheme.error),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondaryContainer,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: baseTextTheme.labelMedium?.copyWith(color: colorScheme.onSecondaryContainer),
        secondaryLabelStyle: baseTextTheme.labelMedium?.copyWith(color: colorScheme.onPrimaryContainer),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        side: BorderSide.none,
        checkmarkColor: colorScheme.onPrimaryContainer,
        iconTheme: IconThemeData(color: colorScheme.onSecondaryContainer, size: 18),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: baseTextTheme.headlineSmall?.copyWith(color: colorScheme.onSurface),
        contentTextStyle: baseTextTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        AppSpacing(),
      ],
    );
  }
}

/// Defines standardized spacing values for the application.
/// Access via `Theme.of(context).extension<AppSpacing>()!`
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xxs = 2.0,
    this.xs = 4.0,
    this.s = 8.0,
    this.m = 12.0,
    this.l = 16.0,
    this.xl = 24.0,
    this.xxl = 32.0,
    this.xxxl = 48.0,
    this.edge = 16.0,
    this.cardPadding = 12.0,
    this.iconSizeSmall = 16.0,
    this.iconSizeMedium = 24.0,
    this.iconSizeLarge = 32.0,
    this.buttonHeight = 48.0,
    this.inputHeight = 56.0,
    this.borderRadiusSmall = 4.0,
    this.borderRadiusMedium = 8.0,
    this.borderRadiusLarge = 12.0,
    this.borderRadiusXLarge = 24.0,
    this.listBottom = 80.0,
  });

  final double xxs;
  final double xs;
  final double s;
  final double m;
  final double l;
  final double xl;
  final double xxl;
  final double xxxl;
  final double edge;
  final double cardPadding;
  final double iconSizeSmall;
  final double iconSizeMedium;
  final double iconSizeLarge;
  final double buttonHeight;
  final double inputHeight;
  final double borderRadiusSmall;
  final double borderRadiusMedium;
  final double borderRadiusLarge;
  final double borderRadiusXLarge;
  final double listBottom;

  @override
  AppSpacing copyWith({
    double? xxs,
    double? xs,
    double? s,
    double? m,
    double? l,
    double? xl,
    double? xxl,
    double? xxxl,
    double? edge,
    double? cardPadding,
    double? iconSizeSmall,
    double? iconSizeMedium,
    double? iconSizeLarge,
    double? buttonHeight,
    double? inputHeight,
    double? borderRadiusSmall,
    double? borderRadiusMedium,
    double? borderRadiusLarge,
    double? borderRadiusXLarge,
    double? listBottom,
  }) {
    return AppSpacing(
      xxs: xxs ?? this.xxs,
      xs: xs ?? this.xs,
      s: s ?? this.s,
      m: m ?? this.m,
      l: l ?? this.l,
      xl: xl ?? this.xl,
      xxl: xxl ?? this.xxl,
      xxxl: xxxl ?? this.xxxl,
      edge: edge ?? this.edge,
      cardPadding: cardPadding ?? this.cardPadding,
      iconSizeSmall: iconSizeSmall ?? this.iconSizeSmall,
      iconSizeMedium: iconSizeMedium ?? this.iconSizeMedium,
      iconSizeLarge: iconSizeLarge ?? this.iconSizeLarge,
      buttonHeight: buttonHeight ?? this.buttonHeight,
      inputHeight: inputHeight ?? this.inputHeight,
      borderRadiusSmall: borderRadiusSmall ?? this.borderRadiusSmall,
      borderRadiusMedium: borderRadiusMedium ?? this.borderRadiusMedium,
      borderRadiusLarge: borderRadiusLarge ?? this.borderRadiusLarge,
      borderRadiusXLarge: borderRadiusXLarge ?? this.borderRadiusXLarge,
      listBottom: listBottom ?? this.listBottom,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) {
      return this;
    }
    return AppSpacing(
      xxs: lerpDouble(xxs, other.xxs, t)!,
      xs: lerpDouble(xs, other.xs, t)!,
      s: lerpDouble(s, other.s, t)!,
      m: lerpDouble(m, other.m, t)!,
      l: lerpDouble(l, other.l, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
      xxl: lerpDouble(xxl, other.xxl, t)!,
      xxxl: lerpDouble(xxxl, other.xxxl, t)!,
      edge: lerpDouble(edge, other.edge, t)!,
      cardPadding: lerpDouble(cardPadding, other.cardPadding, t)!,
      iconSizeSmall: lerpDouble(iconSizeSmall, other.iconSizeSmall, t)!,
      iconSizeMedium: lerpDouble(iconSizeMedium, other.iconSizeMedium, t)!,
      iconSizeLarge: lerpDouble(iconSizeLarge, other.iconSizeLarge, t)!,
      buttonHeight: lerpDouble(buttonHeight, other.buttonHeight, t)!,
      inputHeight: lerpDouble(inputHeight, other.inputHeight, t)!,
      borderRadiusSmall: lerpDouble(borderRadiusSmall, other.borderRadiusSmall, t)!,
      borderRadiusMedium: lerpDouble(borderRadiusMedium, other.borderRadiusMedium, t)!,
      borderRadiusLarge: lerpDouble(borderRadiusLarge, other.borderRadiusLarge, t)!,
      borderRadiusXLarge: lerpDouble(borderRadiusXLarge, other.borderRadiusXLarge, t)!,
      listBottom: lerpDouble(listBottom, other.listBottom, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (other is! AppSpacing) {
      return false;
    }
    final AppSpacing otherSpacing = other;
    return xxs == otherSpacing.xxs &&
           xs == otherSpacing.xs &&
           s == otherSpacing.s &&
           m == otherSpacing.m &&
           l == otherSpacing.l &&
           xl == otherSpacing.xl &&
           xxl == otherSpacing.xxl &&
           xxxl == otherSpacing.xxxl &&
           edge == otherSpacing.edge &&
           cardPadding == otherSpacing.cardPadding &&
           iconSizeSmall == otherSpacing.iconSizeSmall &&
           iconSizeMedium == otherSpacing.iconSizeMedium &&
           iconSizeLarge == otherSpacing.iconSizeLarge &&
           buttonHeight == otherSpacing.buttonHeight &&
           inputHeight == otherSpacing.inputHeight &&
           borderRadiusSmall == otherSpacing.borderRadiusSmall &&
           borderRadiusMedium == otherSpacing.borderRadiusMedium &&
           borderRadiusLarge == otherSpacing.borderRadiusLarge &&
           borderRadiusXLarge == otherSpacing.borderRadiusXLarge &&
           listBottom == otherSpacing.listBottom;
  }

  @override
  int get hashCode => Object.hash(
    xxs, xs, s, m, l, xl, xxl, xxxl, edge, cardPadding,
    iconSizeSmall, iconSizeMedium, iconSizeLarge, buttonHeight, inputHeight,
    borderRadiusSmall, borderRadiusMedium, borderRadiusLarge, borderRadiusXLarge,
    listBottom
  );
}

// Example of how to use responsive sizing/spacing values with ThemeExtensions:
// Define a class for your custom spacing
// class AppSpacing extends ThemeExtension<AppSpacing> {
//   const AppSpacing({
//     this.small = 8.0,
//     this.medium = 16.0,
//     this.large = 24.0,
//   });

//   final double small;
//   final double medium;
//   final double large;

//   @override
//   ThemeExtension<AppSpacing> copyWith({double? small, double? medium, double? large}) {
//     return AppSpacing(
//       small: small ?? this.small,
//       medium: medium ?? this.medium,
//       large: large ?? this.large,
//     );
//   }

//   @override
//   ThemeExtension<AppSpacing> lerp(ThemeExtension<AppSpacing>? other, double t) {
//     if (other is! AppSpacing) {
//       return this;
//     }
//     return AppSpacing(
//       small: lerpDouble(small, other.small, t)!,
//       medium: lerpDouble(medium, other.medium, t)!,
//       large: lerpDouble(large, other.large, t)!,
//     );
//   }
// }

// Then add it to your ThemeData:
// extensions: <ThemeExtension<dynamic>>[
//   const AppSpacing(),
// ],

// And access it in widgets:
// final spacing = Theme.of(context).extension<AppSpacing>()!;
// SizedBox(height: spacing.medium) 