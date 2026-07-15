import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// The single visual signature reused everywhere: a frosted glass panel
/// with a hairline border. Everything else in the UI stays quiet around it.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.md,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.strong = false,
    this.borderColor,
    this.blur = 24,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsets padding;
  final bool strong;
  final Color? borderColor;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: strong ? AppColors.glassFillStrong : AppColors.glassFill,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: borderColor ?? AppColors.glassBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}
