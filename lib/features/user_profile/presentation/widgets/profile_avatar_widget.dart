import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:eventshop_cursor/features/user_profile/data/models/profile_model.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_bloc.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_event.dart';
import 'package:eventshop_cursor/features/user_profile/presentation/bloc/profile_bloc/profile_state.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:eventshop_cursor/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data'; // For Uint8List
import 'package:eventshop_cursor/core/config/app_constants.dart'; // Import AppConstants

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
  static const int _maxAvatarSizeBytes = 2 * 1024 * 1024;

  Future<void> _pickAndCropImage() async {
    if (!widget.editable) return;
    final l10n = AppLocalizations.of(context)!;

    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80, 
      );

      if (pickedFile == null) return; 

      final fileBytes = await pickedFile.readAsBytes();
      if (fileBytes.lengthInBytes > _maxAvatarSizeBytes) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.avatarTooLargeError((_maxAvatarSizeBytes / (1024 * 1024)).toStringAsFixed(0))),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // Calculate dynamic cropper size based on screen dimensions, simplified for now
      final screenSize = MediaQuery.of(context).size;
      final screenWidth = screenSize.width;
      final screenHeight = screenSize.height;

      double cropperDialogWidth;
      double cropperDialogHeight;

      // Calculate width: 70% of screen width, clamped between 50px and 450px (as per user's last change)
      cropperDialogWidth = (screenWidth * 0.6).clamp(30.0, 450.0);
      
      // Calculate height: 70% of screen height, clamped between 50px and 450px
      // We use a similar clamping range for height, but it can be adjusted if needed.
      cropperDialogHeight = (screenHeight * 0.6).clamp(30.0, 250.0);

      // To maintain a somewhat consistent experience, we could choose the smaller of the two dimensions
      // if we want to lean towards a square, or allow them to be independent.
      // For now, let them be independent to best fit the screen constraints.

      final dynamic cropResult = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
              toolbarTitle: l10n.cropperToolbarTitle,
              toolbarColor: Theme.of(context).colorScheme.primary,
              toolbarWidgetColor: Colors.white,
              initAspectRatio: CropAspectRatioPreset.square,
              lockAspectRatio: true,
              cropStyle: CropStyle.circle,
              aspectRatioPresets: [ 
                CropAspectRatioPreset.square, 
              ]),
          IOSUiSettings(
            title: l10n.cropperToolbarTitle,
            aspectRatioLockEnabled: true, 
            resetAspectRatioEnabled: false,
            showCancelConfirmationDialog: true,
            cancelButtonTitle: l10n.cancel,
            doneButtonTitle: l10n.done,
            aspectRatioPresets: [ 
              CropAspectRatioPreset.square,
            ],
          ),
          WebUiSettings(
            context: context,
            size: CropperSize(width: cropperDialogWidth.round(), height: cropperDialogHeight.round()),
            presentStyle: WebPresentStyle.dialog, 
            initialAspectRatio: 1.0 / 1.0,
            viewwMode: WebViewMode.mode_3,
            dragMode: WebDragMode.move,
            minContainerWidth: 30,
            minContainerHeight: 30,
            rotatable: true,
            scalable: true,
            zoomable: true,
            zoomOnTouch: true,
            zoomOnWheel: true
          ),
        ],
        compressQuality: 75, 
        maxWidth: 512,      
        maxHeight: 512,
      );

      if (cropResult != null && mounted) {
        if (cropResult is String) {
          print('Web crop result (String): $cropResult');
          UriData? uriData = Uri.tryParse(cropResult)?.data;
          if (uriData != null && uriData.isBase64) {
            final Uint8List imageBytes = uriData.contentAsBytes();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Web image (base64) ready. Upload logic needs adapting.')),
            );
          } else if (cropResult.startsWith('blob:')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Web image (blob URL) ready. Upload logic needs adapting.')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Web crop returned unhandled string format.')),
            );
          }
        } else if (cropResult is CroppedFile) {
          context.read<ProfileBloc>().add(
                UpdateAvatar(
                  userId: widget.userId,
                  imageFile: File(cropResult.path),
                  oldAvatarUrl: widget.currentAvatarUrl,
                ),
              );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Unknown crop result type: ${cropResult.runtimeType}')),
          );
          print('Unknown crop result type: ${cropResult.runtimeType}');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.avatarPickCropError(e.toString())),
            backgroundColor: Colors.red,
          ),
        );
      }
      print('Error picking/cropping image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileUpdateSuccess) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.avatarUpdatedSuccessfully),
                backgroundColor: Colors.green,
              ),
            );
        } else if (state is ProfileError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(l10n.avatarUpdateFailed(state.message)),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
        }
      },
      builder: (context, state) {
        String? displayAvatarUrl = widget.currentAvatarUrl;
        String? displayName = 'User'; // Default display name
        String? userEmail = ''; // Default email

        ProfileModel? profileForDisplay;
        if (state is ProfileLoaded) {
          profileForDisplay = state.profile;
        } else if (state is ProfileUpdateSuccess) {
          profileForDisplay = state.updatedProfile;
        } else if (state is ProfileUpdateInProgress && state.currentProfile != null) {
          profileForDisplay = state.currentProfile;
        }

        if (profileForDisplay != null) {
          displayAvatarUrl = profileForDisplay.avatarUrl;
          displayName = profileForDisplay.displayName ?? profileForDisplay.firstName ?? profileForDisplay.username ?? 'User';
          userEmail = profileForDisplay.email ?? '';
        } else if (widget.currentAvatarUrl != null && state is ProfileInitial) {
          // Keep widget.currentAvatarUrl if available and state is initial
        }

        Widget avatarContent;
        if (displayAvatarUrl != null && displayAvatarUrl.isNotEmpty) {
          avatarContent = CircleAvatar(
            radius: widget.radius,
            backgroundImage: NetworkImage(displayAvatarUrl),
            onBackgroundImageError: (exception, stackTrace) {
              print('Error loading avatar image: $exception');
              // To trigger a rebuild to show initials, we might need to dispatch an event
              // or ensure the BLoC handles this. For now, it will show a broken image icon.
            },
          );
        } else {
          String initials = _getInitials(displayName, userEmail);
          avatarContent = CircleAvatar(
            radius: widget.radius,
            backgroundColor: _avatarColor(displayName),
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
              SizedBox(
                width: widget.radius * 2,
                height: widget.radius * 2,
                child: CircularProgressIndicator(
                  strokeWidth: 3.0, // Thinner stroke for overlay
                  valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.onPrimaryContainer),
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                ),
              ),
            if (widget.editable && state is! ProfileUpdateInProgress)
              Positioned(
                bottom: 0,
                right: 0,
                child: InkWell(
                  onTap: _pickAndCropImage,
                  borderRadius: BorderRadius.circular(widget.radius * 0.3), // For tap ripple
                  child: Material(
                     elevation: 2.0, // Add some elevation
                     shape: const CircleBorder(),
                     color: Theme.of(context).colorScheme.secondaryContainer, // Use container color
                     child: Padding(
                       padding: EdgeInsets.all(widget.radius * 0.08), // Adjust padding
                       child: Icon(
                        Icons.edit,
                        size: widget.radius * 0.35,
                        color: Theme.of(context).colorScheme.onSecondaryContainer, // Use onContainer color
                                           ),
                     ),
                  )
                ),
              ),
          ],
        );
      },
    );
  }

  String _getInitials(String? displayName, String? email) {
    if (displayName != null && displayName.trim().isNotEmpty) {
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
    final String name = displayName?.trim().isNotEmpty == true ? displayName! : "Default User";
    final int hash = name.hashCode;
    final theme = Theme.of(context);

    final List<Color> themeColors = [
      theme.colorScheme.primaryContainer,
      theme.colorScheme.secondaryContainer,
      theme.colorScheme.tertiaryContainer,
    ];

    final color = themeColors[hash.abs() % themeColors.length]; // Use hash.abs()
    
    // Basic check for contrast. A more robust solution uses luminance.
    // Assuming white text for initials.
    if (ThemeData.estimateBrightnessForColor(color) == Brightness.light && 
        (color == theme.colorScheme.primaryContainer || 
         color == theme.colorScheme.secondaryContainer || 
         color == theme.colorScheme.tertiaryContainer)) {
      // If a light container color is picked, and we expect dark text on it, but we use white text here...
      // This logic might need refinement based on actual theme color definitions.
      // For now, if it's a light variant, use the primary color directly for better contrast with white.
      return theme.colorScheme.primary; 
    }
    return color;
  }
}

// New StatefulWidget for the Web Cropper Dialog (based on documentation example structure)
class _WebCropDialog extends StatefulWidget {
  final Widget cropperWidget;
  final Function initCropper; 
  final Function onCrop;      

  const _WebCropDialog({
    required this.cropperWidget,
    required this.initCropper,
    required this.onCrop,
  });

  @override
  State<_WebCropDialog> createState() => _WebCropDialogState();
}

class _WebCropDialogState extends State<_WebCropDialog> {
  @override
  void initState() {
    super.initState();
    (widget.initCropper as void Function())(); 
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dialogTheme = Theme.of(context).dialogTheme;
    final buttonTheme = Theme.of(context).elevatedButtonTheme.style;
    final textButtonTheme = Theme.of(context).textButtonTheme.style;
    final spacing = Theme.of(context).extension<AppSpacing>()!;

    return Dialog(
      shape: dialogTheme.shape ?? RoundedRectangleBorder(borderRadius: BorderRadius.circular(spacing.borderRadiusLarge)),
      backgroundColor: dialogTheme.backgroundColor ?? Theme.of(context).colorScheme.surfaceContainerHigh,
      insetPadding: EdgeInsets.all(spacing.edge), 
      child: LayoutBuilder(
        builder: (context, constraints) {
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * 0.9, 
              maxWidth: constraints.maxWidth > 600 ? 600 : constraints.maxWidth * 0.95, 
            ),
            child: Padding(
              padding: EdgeInsets.all(spacing.l),
              child: Column(
                mainAxisSize: MainAxisSize.min, 
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.cropperToolbarTitle,
                    style: dialogTheme.titleTextStyle ?? Theme.of(context).textTheme.headlineSmall,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: spacing.l),
                  Expanded(
                    child: SingleChildScrollView( 
                      child: widget.cropperWidget,
                    ),
                  ),
                  SizedBox(height: spacing.l),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        style: textButtonTheme,
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                      SizedBox(width: spacing.s),
                      ElevatedButton(
                        style: buttonTheme,
                        onPressed: () async {
                          final String? result = await (widget.onCrop as Future<String?> Function())(); 
                          if (mounted) {
                            Navigator.of(context).pop(result);
                          }
                        },
                        child: Text(l10n.done),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
} 