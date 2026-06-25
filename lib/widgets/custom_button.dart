import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final Color? color;
  final bool isSecondary;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.color,
    this.isSecondary = false,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final baseColor = widget.color ?? theme.colorScheme.primary;

    Widget buttonContent = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                widget.isSecondary 
                    ? baseColor 
                    : (isDark ? Colors.black : Colors.white)
              ),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (widget.icon != null) ...[
          Icon(
            widget.icon,
            size: 18,
            color: widget.isSecondary 
                ? baseColor 
                : (isDark ? Colors.black : Colors.white),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          widget.text,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: widget.isSecondary 
                ? baseColor 
                : (isDark ? Colors.black : Colors.white),
          ),
        ),
      ],
    );

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.isLoading ? null : widget.onPressed,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        transform: Matrix4.identity()..scale(_isPressed ? 0.97 : 1.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: widget.isSecondary 
              ? Colors.transparent 
              : baseColor.withOpacity(widget.onPressed == null ? 0.4 : 1.0),
          border: widget.isSecondary 
              ? Border.all(color: baseColor.withOpacity(widget.onPressed == null ? 0.4 : 1.0), width: 1.5)
              : null,
          boxShadow: [
            if (!widget.isSecondary && widget.onPressed != null)
              BoxShadow(
                color: baseColor.withOpacity(0.3),
                blurRadius: _isPressed ? 4 : 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        child: buttonContent,
      ),
    )
    .animate(target: widget.onPressed != null ? 1 : 0)
    .fade(duration: 300.ms);
  }
}
