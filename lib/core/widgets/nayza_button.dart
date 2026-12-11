import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';

/// Use [filled] for the single main action of a screen and [outlined] for
/// everything next to it.
enum NayzaButtonVariant { filled, outlined }

class NayzaButton extends StatefulWidget {
  final String text;

  /// Null makes the button look and behave as disabled.
  final VoidCallback? onPressed;
  final NayzaButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final Color? color;
  final bool isFullWidth;
  final double? height;
  final double? fontSize;
  final double? iconSize;
  final EdgeInsetsGeometry? padding;

  const NayzaButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = NayzaButtonVariant.filled,
    this.isLoading = false,
    this.icon,
    this.color,
    this.isFullWidth = true,
    this.height,
    this.fontSize,
    this.iconSize,
    this.padding,
  });

  @override
  State<NayzaButton> createState() => _NayzaButtonState();
}

class _NayzaButtonState extends State<NayzaButton> {
  static const double _disabledOpacity = 0.4;
  static final BorderRadius _radius = BorderRadius.circular(16);

  bool _isPressed = false;

  bool get _isEnabled => widget.onPressed != null && !widget.isLoading;
  bool get _isFilled => widget.variant == NayzaButtonVariant.filled;
  Color get _color => widget.color ?? AppTheme.electricGold;
  Color get _contentColor => _isFilled ? AppTheme.surfaceNavy : _color;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: _isEnabled,
      child: AnimatedScale(
        scale: _isPressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeInOut,
        child: Opacity(
          opacity: _isEnabled || widget.isLoading ? 1 : _disabledOpacity,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              width: widget.isFullWidth ? double.infinity : null,
              height: widget.height ?? 54,
              decoration: _buildDecoration(),
              child: InkWell(
                onTap: _isEnabled ? widget.onPressed : null,
                onHighlightChanged: (isPressed) {
                  if (mounted) setState(() => _isPressed = isPressed);
                },
                borderRadius: _radius,
                child: Padding(
                  padding: widget.padding ??
                      const EdgeInsets.symmetric(horizontal: 12),
                  child: _buildContent(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    if (!_isFilled) {
      return BoxDecoration(
        borderRadius: _radius,
        border: Border.all(color: _color, width: 1.5),
      );
    }
    return BoxDecoration(
      borderRadius: _radius,
      gradient: LinearGradient(
        colors: [_color, _color.withValues(alpha: 0.85)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        if (_isEnabled)
          BoxShadow(
            color: _color.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
      ],
    );
  }

  Widget _buildContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      children: [
        if (widget.isLoading) ...[
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _contentColor,
            ),
          ),
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          Icon(widget.icon, color: _contentColor, size: widget.iconSize ?? 18),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.text.toUpperCase(),
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _contentColor,
                fontWeight: FontWeight.bold,
                fontSize: widget.fontSize ?? 14,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
