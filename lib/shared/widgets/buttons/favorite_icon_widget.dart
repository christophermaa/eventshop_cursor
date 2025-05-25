import 'package:flutter/material.dart';

/// {@template favorite_icon_widget}
/// A widget that displays a heart icon that can be toggled between
/// favorite (filled) and not favorite (outlined) states.
///
/// This is a stateful widget that manages its own liked state.
/// In a real application, this state would likely be driven by a BLoC
/// or other state management solution connected to a backend service.
/// {@endtemplate}
class FavoriteIconWidget extends StatefulWidget {
  /// Initial liked state. Defaults to false.
  final bool initialIsLiked;

  /// Size of the icon. Defaults to 24.0.
  final double iconSize;

  /// Callback when the liked state changes.
  final ValueChanged<bool>? onChanged;

  /// {@macro favorite_icon_widget}
  const FavoriteIconWidget({
    super.key,
    this.initialIsLiked = false,
    this.iconSize = 24.0,
    this.onChanged,
  });

  @override
  State<FavoriteIconWidget> createState() => _FavoriteIconWidgetState();
}

class _FavoriteIconWidgetState extends State<FavoriteIconWidget> {
  late bool _isLiked;

  @override
  void initState() {
    super.initState();
    _isLiked = widget.initialIsLiked;
  }

  void _toggleFavorite() {
    setState(() {
      _isLiked = !_isLiked;
    });
    widget.onChanged?.call(_isLiked);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(
        _isLiked ? Icons.favorite : Icons.favorite_border,
        color: _isLiked ? colorScheme.primary : colorScheme.onSurfaceVariant.withOpacity(0.7),
        size: widget.iconSize,
      ),
      padding: EdgeInsets.zero, // Remove default IconButton padding
      constraints: const BoxConstraints(), // Allow icon to be sized by iconSize
      tooltip: _isLiked ? 'Remove from favorites' : 'Add to favorites', // TODO: Localize
      onPressed: _toggleFavorite,
    );
  }
} 