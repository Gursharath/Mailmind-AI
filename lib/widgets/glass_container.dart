import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double radius;
  final double padding;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final double borderOpacity;

  const GlassContainer({
    super.key,
    required this.child,
    this.radius = 16.0,
    this.padding = 16.0,
    this.width,
    this.height,
    this.alignment,
    this.borderOpacity = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: alignment,
      decoration: AppTheme.glassDecoration(
        context: context,
        radius: radius,
        borderOpacity: borderOpacity,
      ),
      padding: EdgeInsets.all(padding),
      child: child,
    );
  }
}
