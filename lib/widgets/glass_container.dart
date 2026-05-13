import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double blurRadius;
  final double borderRadius;
  final Color? color;
  final BoxBorder? border;
  final Color? glowColor;
  final double glowIntensity;
  final List<BoxShadow>? shadows;

  const GlassContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.blurRadius = 20.0,
    this.borderRadius = 20.0,
    this.color,
    this.border,
    this.glowColor,
    this.glowIntensity = 0.0,
    this.shadows,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveGlow = glowColor != null && glowIntensity > 0;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadows ?? [
          if (effectiveGlow)
            BoxShadow(
              color: glowColor!.withOpacity(glowIntensity * 0.4),
              blurRadius: 24,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 0,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurRadius, sigmaY: blurRadius),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: color == null
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xCCFFFFFF), // 80% white
                        Color(0xB3FFFFFF), // 70% white
                      ],
                    )
                  : null,
              color: color,
              border: border ??
                  Border.all(
                    color: Colors.white.withOpacity(0.7),
                    width: 1.5,
                  ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
